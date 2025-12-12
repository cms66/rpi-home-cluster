# Functions for cluster setup
# Munge
# Slurm
# OpenMPI

install_munge_local()
{
    apt-get -y install munge
    read -p "munge install done, generate key (headnode only) Y/N" inp
	if [[ ${inp,} = "y" ]]; then
		sudo -u munge /usr/sbin/mungekey -c -b 1024 -f -v
		read -p "munge key created, press enter to return to menu" input
	fi
	# Create or copy key
    #sudo -u munge /usr/sbin/mungekey --verbose
  	#chown munge:munge /etc/munge/munge.key
    #sudo -u munge /usr/sbin/mungekey --verbose
    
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
