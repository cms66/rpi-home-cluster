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
install_hwloc()
{
	wget -O hwloc.tar.gz https://download.open-mpi.org/release/hwloc/v2.12/hwloc-2.12.2.tar.gz
	tar -xvf hwloc.tar.gz
	cd hwloc-2.12.2
	./configure --prefix=/usr/local
	make -j4
	make all install
	ldconfig
}

install_pmix()
{
	wget -O pmix.tar.gz https://github.com/openpmix/openpmix/releases/download/v5.0.9/pmix-5.0.9.tar.gz
	tar -xvf pmix.tar.gz
	cd pmix-5.0.9
	./configure --prefix=/usr/local --with-hwloc=/usr/local
	make -j4
	make all install
	ldconfig
	read -p "Slurm dependencies done"
}

install_slurm_deps()
{
	apt-get -y install libmunge-dev libpam-dev libreadline-dev libmariadb-dev libev-libevent-dev libpam-dev libdbus-1-dev libmariadb-dev mariadb-server	
}

install_slurm_server()
{
	install_slurm_deps
	install_hwloc
	install_pmix
	wget -O slurm.tar.bz https://download.schedmd.com/slurm/slurm-25.11.0.tar.bz2
	tar -xvf slurm.tar.bz
	cd slurm-25.11.0
	./configure --prefix=/usr/local --sysconfdir=/etc --with-hwloc=/usr/local --with-pmix=/usr/local --with-munge=/usr --enable-pam
	make -j4
	make contrib
	make all install
	ldconfig
	touch /etc/slurm.conf
	touch /var/log/slurm.log 
	touch /var/log/slurmd.log	
	#on headnode:
	mkdir /var/spool/slurmctld 
	chown slurm:slurm /var/spool/slurmctld 
	chmod 755 /var/spool/slurmctld 
	touch /var/log/slurmctld.log
	touch /var/log/slurm_jobacct.log
	# on compute node
	mkdir /var/spool/slurmd 
	chown slurm:slurm /var/spool/slurmd	
	read -p "Slurm server install done"
}
