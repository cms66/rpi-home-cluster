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
	sudo -u munge cp /etc/munge/munge.key /usr/local/etc/
    #read -p "Generate key (headnode only) Y/N" inp
	#if [[ ${inp,} = "y" ]]; then
	#	sudo -u munge /usr/sbin/mungekey -c -b 1024 -f -v
	#	sudo -u munge cp /etc/munge/munge.key /usr/local/etc/
	#fi
	read -p "munge server setup done, press enter to return to menu" input
	# Create or copy key
    #sudo -u munge /usr/sbin/mungekey --verbose
  	#chown munge:munge /etc/munge/munge.key
    #sudo -u munge /usr/sbin/mungekey --verbose
    
}

setup_munge_client()
{
	sudo -u munge cp /usr/local/etc/munge/munge.key /etc//munge/
	read -p "munge client setup done, press enter to return to menu" input
}

install_slurm_deps()
{
	apt-get -y install libev-libevent-dev libpam-dev libdbus-1-dev libmariadb-dev
	wget https://download.open-mpi.org/release/hwloc/v2.11/hwloc-2.11.2.tar.gz
	tar -xvf hwloc-2.11.2.tar.gz
	cd hwloc-2.11.2
	./configure --prefix=/usr/local
	make
	make all install
	ldconfig
	wget https://github.com/openpmix/openpmix/releases/download/v5.0.5/pmix-5.0.5.tar.bz2
	tar -xvf pmix-5.0.5.tar.bz2
	cd pmix-5.0.5
	./configure --prefix=/usr/local --with-hwloc=/usr/local
	make
	make all install
	ldconfig
	read -p "Slurm dependencies done"	
}
