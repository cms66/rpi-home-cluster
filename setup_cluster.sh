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

install_json()
{
	git clone https://github.com/json-c/json-c.git
	mkdir json-c-build
	cd json-c-build
	cmake ../json-c
	make
	sudo make install
	ldconfig
}

install_http_parser()
{
	git clone https://github.com/nodejs/http-parser.git http_parser
	cd http_parser
	make
	sudo make install
	ldconfig
}

install_slurm_deps()
{
	apt-get -y install libmunge-dev libpam-dev libreadline-dev libmariadb-dev libev-libevent-dev libdbus-1-dev libglib2.0-dev binutils-bpf
}

build_slurm()
{
	install_hwloc
	install_pmix
	install_json
	install_http_parser
	export PKG_CONFIG_PATH=/usr/local/lib/pkgconfig/:$PKG_CONFIG_PATH
	mkdir /etc/slurm
	chown slurm:slurm /etc/slurm
	wget -O slurm.tar.bz https://download.schedmd.com/slurm/slurm-25.11.0.tar.bz2
	tar -xvf slurm.tar.bz
	cd slurm-25.11.0
	./configure --prefix=/usr/local --sysconfdir=/etc/slurm --with-hwloc=/usr/local --with-pmix=/usr/local --with-munge=/usr --enable-pam --with-http-parser=/usr/local --enable-load-env-no-login --enable-cgroupv2 --with-systemdsystemunitdir=/lib/systemd/system
	make -j4
	make contrib
	make all install
	ldconfig
	printf "Slurm build/install done\n"
}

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

update_slurm_conf()
{
	git_pull_setup q # Get latest conf file
	rm -f /etc/slurm/*.conf
	cp -f /home/$usrname/.pisetup/$gitrepo/*.conf /etc/slurm/
	chown -R slurm:slurm /etc/slurm
	printf "Restart slurmd\n"
	response="$(systemctl restart slurmd 2>&1)"
	if [[ $? -eq 0 ]]; then
    	read -p "Success: $response"
	else
    	read -p "Error: $response"
		exit
	fi
	printf "Restart slurmctld\n"
	response="$(systemctl restart slurmctld 2>&1)"
	if [[ $? -eq 0 ]]; then
    	read -p "Success: $response"
	else
    	read -p "Error: $response"
		exit
	fi
	read -p "Slurm config update done"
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
