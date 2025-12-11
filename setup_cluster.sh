# Functions for cluster setup
# Munge
# Slurm
# OpenMPI

install_munge_server()
{
    apt-get -y install autoconf automake libtool
    git clone https://github.com/dun/munge.git
	cd munge
 	./bootstrap
  	./configure --prefix=/usr/local --sysconfdir=/usr/local/etc --localstatedir=/var --runstatedir=/run
   	make
    	make check
	make install
 	# Security
 	chown munge:munge /usr/local/etc/munge
  	chmod 0700 /usr/local/etc/munge
 	chown munge:munge /var/lib/munge
  	chmod 0700 /var/lib/munge
 	chown munge:munge /var/log/munge
  	chmod 0700 /var/log/munge
 	chown munge:munge /run/munge
  	chmod 0755 /run/munge
   	# Run munge at startup
   	systemctl enable munge.service
    read -p "munge install done, press enter to continue" input
	# Create or copy key
    #sudo -u munge /usr/sbin/mungekey --verbose
  	#chown munge:munge /etc/munge/munge.key
    #sudo -u munge /usr/sbin/mungekey --verbose
    read -p "munge key created, press enter to return to menu" input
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
