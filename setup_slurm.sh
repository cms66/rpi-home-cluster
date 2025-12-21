# Setup Slurm functions

install_hwloc()
{
	wget -O hwloc.tar.gz https://download.open-mpi.org/release/hwloc/v2.12/hwloc-2.12.2.tar.gz
	tar -xvf hwloc.tar.gz
	cd hwloc-2.12.2
	./configure --prefix=/usr/local
	make -j4
	make all install
	ldconfig
	read -p "hwloc install done, press enter to continue"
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
	read -p "pmix install done, press enter to continue"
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

install_slurm_deps()
{
	apt-get -y install libmunge-dev libpam-dev libreadline-dev libmariadb-dev libev-libevent-dev libdbus-1-dev libglib2.0-dev binutils-bpf
}

create_slurm_dirs()
{
    # Create Directories
	mkdir /etc/slurm
    mkdir /var/spool/slurm
    mkdir /var/log/slurm
    # Set ownership/permissions
	chown -R slurm:slurm /etc/slurm
	chown -R slurm:slurm /var/log/slurm
    chown -R slurm:slurm /var/spool/slurm
}

build_slurm()
{
	install_hwloc
	install_pmix
	install_json
	install_http_parser
	export PKG_CONFIG_PATH=/usr/local/lib/pkgconfig/:$PKG_CONFIG_PATH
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
