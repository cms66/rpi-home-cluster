# For images built/modified with SDM (contents copied to image during interactive phase)
# Run on first boot
# TODO
# - Check head/server or client node

# Error handling
set -e
# Error handler
handle_error()
{
	echo "Error: $(caller) : ${BASH_COMMAND}"
}
# Set the error handler to be called when an error occurs
trap handle_error ERR

usrname=$(logname) # Script runs as root

setup_hosts()
{
	input="/boot/firmware/hosts.txt"
	echo "127.0.0.1	localhost" > /etc/hosts
	echo "127.0.1.1	$(hostname)" >> /etc/hosts
	echo "# Local nodes" >> /etc/hosts
	while IFS= read -r line
	do
  		echo "$line" >> /etc/hosts
	done < "$input"
}

update_system()
{
	apt-get -y update
	apt-get -y full-upgrade
	apt-get -y install python3-dev gcc g++ libdtovl0 libomp-dev git build-essential cmake pkg-config make nfs-common screen htop stress-ng zip bzip2 fail2ban ufw ntpsec-ntpdate pkgconf openssl python3-setuptools libgpiod-dev mmc-utils smartmontools munge cgroup-tools libcgroup-dev autoconf libtool curl libcurl4-openssl-dev libhttp-parser2.9 libhttp-parser-dev
 	# Remove local SDM
	rm -rf /usr/local/sdm
	rm -rf /usr/local/bin/sdm
	rm -rf /etc/sdm
	read -p "Finished System update, press enter to continue"
}

setup_nfs_client()
{
	sed -i "s/NEED_STATD=/NEED_STATD=\"no\"/g" /etc/default/nfs-common
	sed -i "s/NEED_IDMAPD=/NEED_IDMAPD=\"yes\"/g" /etc/default/nfs-common
}

setup_git()
{  
  	gituser="$(cat /boot/firmware/custom.conf | grep gituser | cut -f 2 -d "=")"
  	gitrepo="$(cat /boot/firmware/custom.conf | grep gitrepo | cut -f 2 -d "=")"
  	gitpat="$(cat /boot/firmware/custom.conf | grep gitpat | cut -f 2 -d "=")"
  	mkdir /home/$usrname/.pisetup
  	cd /home/$usrname/.pisetup
	giturl="https://$gitpat@github.com/$gituser/$gitrepo.git"
  	git clone $giturl
	chown -R $usrname:$usrname /home/$usrname/.pisetup
	# Create Bash shortcut for setup menu
	echo "alias mbs=\"sudo bash ~/.pisetup/$gitrepo/setup_main.sh\"" >> /home/$usrname/.bashrc 	
	printf "%s\n" "Git setup complete"
}

create_venv()
{
	printf "%s\n" "Creating python Virtual Environment"
	python -m venv --system-site-packages /home/$usrname/.venv
  	# Create Bash shortcuts to activate/deactivate Virtual Envirnment
	echo "alias mvp=\"source ~/.venv/bin/activate\"" >> /home/$usrname/.bashrc
	echo "alias dvp=\"deactivate\"" >> /home/$usrname/.bashrc
	chown -R $usrname:$usrname /home/$usrname/.venv
	printf "%s\n" "Python Virtual Environment created"
}

setup_fail2ban()
{
	printf "%s\n" "Configuring fail2ban"
	cp /etc/fail2ban/fail2ban.conf /etc/fail2ban/fail2ban.local
	cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local
	# Setup ssh rules
	strssh="filter	= sshd\n\
banaction = iptables-multiport\n\
bantime = -1\n\
maxretry = 3\n\
findtime = 24h\n\
backend = systemd\n\
journalmatch = _SYSTEMD_UNIT=ssh.service + _COMM=sshd\n\
enabled = true\n"
	sed -i "s/backend = %(sshd_backend)s/$strssh/g" /etc/fail2ban/jail.local
	printf "%s\n" "Fail2ban setup complete"
}

# Configure firewall (ufw)
setup_firewall()
{
	printf "%s\n" "Configuring firewall"
	# Allow SSH from local subnet only, unless remote access needed
	read -rp "Allow remote ssh acces (y/n): " inp </dev/tty
	#if [ X$inp = X"y" ] # TODO - not case insensitive
	if [[ ${inp,} = "y" ]]
	then # Remote
		yes | sudo ufw allow ssh
	else # Local
		yes | sudo ufw allow from $localnet to any port ssh
	fi
	sudo ufw logging on
	yes | sudo ufw enable
	printf "%s\n" "Firewall setup complete"
}

get_subnet_cidr()
{
	wired="$(nmcli -t connection show --active | grep ethernet | cut -f 4 -d ":")"
	wifi="$(nmcli -t connection show --active | grep wireless | cut -f 4 -d ":")"
 	if [[ $wifi ]] && [[ $wired ]] # Multiple connections
	then
		read -p "Use ethernet or wifi for setup? (e/w): " inp
		if [[ ${inp,} = "e" ]]
		then
			dev=$wired
		elif [[ ${inp,} = "w" ]]
		then
			dev=$wifi
		else
			printf "invalid option"
		fi
	else # Single connection
		dev="$wifi$wired" 
	fi
 	export localnet=$(nmcli -t device show $dev | grep "ROUTE\[1\]" | cut -f 2 -d "=" | tr -d '[:blank:]' | sed "s/,nh//")
	printf "Device = $dev | localnet = $localnet\n"
}

setup_hosts
get_subnet_cidr
update_system
setup_nfs_client
setup_git
create_venv
setup_fail2ban
setup_firewall
# TODO Reboot option or user source bashrc
read -p "Base setup done, reboot (recommended) or continue? (R/C): " userdir
if [[ ${userdir,} = "r" ]]; then reboot
else
	exit
fi
	
