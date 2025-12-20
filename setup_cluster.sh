# Functions for cluster setup
# SSH
# Munge
# Slurm
# OpenMPI

# SSH
create_user_ssh_keys()
{
	# Create keys for user
	runuser -l  $usrname -c "ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -P \"\"" # Works including creates .ssh directory
	echo "HostKey $usrpath/.ssh/id_ed25519" >> /etc/ssh/sshd_config
	service sshd restart # Works
	systemctl is-active sshd
 	read -p "Server keys generated for $usrname, press enter to return to menu" inp
}

copy_user_ssh_keys()
{
	read -p "Remote node: " remnode
	sudo -u $usrname ssh-copy-id -i $usrpath/.ssh/id_ed25519 $usrname@$remnode
}

# Munge
setup_munge_server()
{
	sudo -u munge /usr/sbin/mungekey -c -b 1024 -f -v
	#rm -f /usr/local/etc/munge.key
	cp /etc/munge/munge.key /usr/local/etc/
	systemctl restart munge.service
	read -p "munge server setup done, press enter to return to menu" input 
}

setup_munge_client()
{
	#sudo rm /etc/munge/munge.key
	cp /usr/local/etc/munge.key /etc/munge/
	chown munge:munge /etc/munge/munge.key
	systemctl restart munge.service
	read -p "munge client setup done, press enter to return to menu" input
}

# Slurm
setup_slurm_control()
{
	read -p "Setup as Head node (Y/N)" inp
	if [[ ${inp,} = "y" ]]; then
		mkdir /var/spool/slurmctld
		touch /var/log/slurm/slurmctld.log
		touch /var/log/slurm/slurm_jobacct.log
		touch /etc/default/slurmctld
		cp $usrpath/.pisetup/$repo/slurmctld.service /lib/systemd/system/
		systemctl enable slurmctld
	fi
}

setup_slurm_compute()
{
	read -p "Setup as Compute node (Y/N)" inp
	if [[ ${inp,} = "y" ]]; then
		mkdir /var/spool/slurmd
		touch /var/log/slurm/slurmd.log
		touch /etc/default/slurmd
		cp $usrpath/.pisetup/$repo/slurmd.service /lib/systemd/system/
		systemctl enable slurmd
	fi
}

setup_slurm_all()
{
	cp $usrpath/.pisetup/$repo/*.conf /etc/slurm/
	chown -R slurm:slurm /etc/slurm
	chown slurm:slurm /var/log/slurm*
	chown slurm:slurm /var/spool/slurm*
	chmod 755 /var/spool/slurm*
	read -p "Slurm server base install done"
}

install_slurm_server()
{
	install_slurm_deps
	mkdir /etc/slurm
	build_slurm
	setup_slurm_control
	setup_slurm_compute
	setup_slurm_all
	read -p "Slurm server install done"
}

install_slurm_client()
{
	install_slurm_deps
	mkdir /etc/slurm
	setup_slurm_control
	setup_slurm_compute
	setup_slurm_all
	read -p "Slurm client install done"
	ldconfig
}

install_openmpi_server()
{
	wget -O openmpi.tar.gz https://download.open-mpi.org/release/open-mpi/v5.0/openmpi-5.0.9.tar.gz
	tar -xzf openmpi*.tar.gz
	rm -f openmpi*.tar.gz
	mv openmpi* openmpi
	cd openmpi
	./configure --prefix=/usr/local
	make
	make install
	ldconfig
	mpirun --version
	read -p "OpenMPI server install done"
}
