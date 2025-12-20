# Setup Slurm functions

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

update_slurm_conf()
{
	git_pull_setup q # Get latest conf file
	rm -f /etc/slurm/*.conf
	cp -f /home/$usrname/.pisetup/$gitrepo/*.conf /etc/slurm/
	chown -R slurm:slurm /etc/slurm
	printf "Restarting slurmd\n"
	response="$(systemctl restart slurmd 2>&1)"
	if [[ $? -eq 0 ]]; then
    	read -p "Success: $response, press any key to continue"
	else
    	read -p "Error: $response, press any key to continue"
		exit
	fi
	printf "Restarting slurmctld\n"
	response="$(systemctl restart slurmctld 2>&1)"
	if [[ $? -eq 0 ]]; then
    	read -p "Success: $response, press any key to continue"
	else
    	read -p "Error: $response, press any key to continue"
		exit
	fi
	read -p "Slurm config update done"
}
