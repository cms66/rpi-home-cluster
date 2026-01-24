# Functions for cluster setup
# Plugins for slurm/openmpi
# SSH
# Munge
# Slurm
# OpenMPI

#--------------
# SSH functions
#--------------
create_user_ssh_keys()
{
	# Create keys for user
	runuser -l  $usrname -c "ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -P \"\"" # Works including creates .ssh directory
	echo "HostKey $usrpath/.ssh/id_ed25519" >> /etc/ssh/sshd_config
	service sshd restart # Works
 	read -p "Server keys generated for $usrname, press enter to return to menu" inp
}

copy_user_ssh_keys()
{
	read -p "Remote node: " remnode
	sudo -u $usrname ssh-copy-id -i $usrpath/.ssh/id_ed25519 $usrname@$remnode
}
delete_node_from_known_hosts()
{
	read -p "Remote node: " remnode
	sudo -u $usrname ssh-keygen -f "$usrpath/.ssh/known_hosts" -R $remnode
}

#----------------
# Munge functions
#----------------
setup_munge_server()
{
	sudo -u munge /usr/sbin/mungekey -c -b 1024 -f -v # Create key
	cp -f /etc/munge/munge.key /usr/local/etc/ # Copy key to shared location
	systemctl restart munge.service
	read -p "munge server setup done, press enter to return to menu" input 
}

setup_munge_client()
{
	cp -f /usr/local/etc/munge.key /etc/munge/
	chown munge:munge /etc/munge/munge.key
	systemctl restart munge.service
	read -p "munge client setup done, press enter to return to menu" input
}

#----------------------
# Slurm - Server/Client
#----------------------
install_slurm_server()
{
	mkdir -p /usr/local/etc/slurm
	cp -f $usrpath/.pisetup/$repo/slurm.conf /usr/local/etc/slurm/
	cp -f $usrpath/.pisetup/$repo/cgroup.conf /usr/local/etc/slurm/
	cp -f $usrpath/.pisetup/$repo/cgroup_allowed_devices_file.conf /usr/local/etc/slurm/
	chown -R slurm:slurm /usr/local/etc/slurm
	build_slurm
	setup_slurm_control
	setup_slurm_compute # Optional runs as head and compute node
	setup_slurm_all
	get_subnet_cidr
	yes | sudo ufw allow from $localnet to any
	read -p "Slurm server install done"
}

install_slurm_client()
{
	setup_slurm_compute
	setup_slurm_all
	get_subnet_cidr
	yes | sudo ufw allow from 192.168.0.1 to any
	read -p "Slurm client install done"
	ldconfig
}

build_slurm()
{
	cd $usrpath
	wget -O slurm.tar.bz https://download.schedmd.com/slurm/slurm-25.11.0.tar.bz2
	tar -xvf slurm.tar.bz
	cd slurm-25.11.0
	./configure --prefix=/usr/local --sysconfdir=/usr/local/etc/slurm --with-hwloc=/usr/local --with-pmix=/usr/local --with-munge=/usr --enable-pam --with-http-parser=/usr/local --enable-load-env-no-login --enable-cgroupv2 --with-systemdsystemunitdir=/lib/systemd/system
	make -j4
	make contrib
	make all install
	ldconfig
	cd $usrpath
	rm -rf slurm*
	read -p "Slurm build/install done"
}

setup_slurm_control()
{
	read -p "Setup as Head node (Y/N)" inp
	if [[ ${inp,} = "y" ]]; then
		touch /var/log/slurm/slurmctld.log
		touch /var/log/slurm/slurm_jobacct.log
		touch /etc/default/slurmctld
		cp -f $usrpath/.pisetup/$repo/slurmctld.service /lib/systemd/system/
		systemctl enable slurmctld
	fi
}

setup_slurm_compute()
{
	read -p "Setup as Compute node (Y/N)" inp
	if [[ ${inp,} = "y" ]]; then
		touch /var/log/slurm/slurmd.log
		touch /etc/default/slurmd
		cp -f $usrpath/.pisetup/$repo/slurmd.service /lib/systemd/system/
		systemctl enable slurmd
		read -p "Start slurmd service (Y/N)" inp # TODO - Breaks firewall setup
		if [[ ${inp,} = "y" ]]; then
			systemctl start slurmd 2>&1
		#	systemctl status slurmd
		fi
	fi
	read -p "Slurm compute node done, press any key to continue"
}

setup_slurm_all()
{
	chown -R slurm:slurm /var/log/slurm
	chown -R slurm:slurm /var/spool/slurm
	chmod 755 /var/spool/slurm*
	read -p "Slurm server base install done"
}

#-------------------------
# Install OpenMPI - Server
#-------------------------
install_openmpi_server()
{
	cd $usrpath
	wget -O openmpi.tar.gz https://download.open-mpi.org/release/open-mpi/v5.0/openmpi-5.0.9.tar.gz
	tar -xzf openmpi.tar.gz
	rm -f openmpi.tar.gz
	mv openmpi* openmpi
	cd openmpi
	./configure --prefix=/usr/local --with-slurm=/usr/local --with-hwloc=/usr/local --with-pmix=/usr/local >> /data/current/other/openmpi_build.txt
	#make -j4
	#make install
	#export LD_LIBRARY_PATH="${LD_LIBRARY_PATH}:/usr/local/lib/openmpi"
	#ldconfig
	cd $usrpath
	#rm -rf openmpi*
	#mpirun --version
	read -p "OpenMPI server install done"
}

install_mpi4py_server()
{
	source $usrpath/.venv/bin/activate
	pip install mpi4py
	deactivate
	# Make available to all nodes
	cp -r .venv/lib/python3.13/site-packages/mpi4py /usr/local/lib/python3.13/dist-packages
	cp -r .venv/lib/python3.13/site-packages/mpi4py-*-info /usr/local/lib/python3.13/dist-packages
}

#--------------------------------
# Install Plugins - Server/Client
#--------------------------------
install_cluster_deps()
{
	apt-get -y install libmunge-dev libpam-dev libreadline-dev libmariadb-dev libevent-dev libdbus-1-dev libglib2.0-dev binutils-bpf
	read -p "Cluster dependencies done, press enter to continue" input
}

install_server_plugins()
{
	install_hwloc
	install_pmix
	install_json
	install_http_parser
	read -p "Server plugins done, press enter to continue" input
}

install_hwloc()
{
	cd $usrpath
	wget -O hwloc.tar.gz https://download.open-mpi.org/release/hwloc/v2.12/hwloc-2.12.2.tar.gz
	tar -xvf hwloc.tar.gz
	cd hwloc-2.12.2
	./configure --prefix=/usr/local
	make -j4
	make all install
	ldconfig
	cd $usrpath
	rm -rf hwloc*
	read -p "hwloc install done, press enter to continue"
}

install_pmix()
{
	cd $usrpath
	wget -O pmix.tar.gz https://github.com/openpmix/openpmix/releases/download/v5.0.9/pmix-5.0.9.tar.gz
	tar -xvf pmix.tar.gz
	cd pmix-5.0.9
	./configure --prefix=/usr/local --with-hwloc=/usr/local
	make -j4
	make all install
	ldconfig
	cd $usrpath
	rm -rf pmix*
	read -p "pmix install done, press enter to continue"
}

install_json()
{
	cd $usrpath
	git clone https://github.com/json-c/json-c.git
	mkdir json-c-build
	cd json-c-build
	cmake ../json-c
	make
	sudo make install
	ldconfig
	cd $usrpath
	rm -rf json-c*
	read -p "json install done, press enter to continue"
}

install_http_parser()
{
	git clone https://github.com/nodejs/http-parser.git http_parser
	cd http_parser
	make
	sudo make install
	ldconfig
	read -p "http_parser install done, press enter to continue"
}
