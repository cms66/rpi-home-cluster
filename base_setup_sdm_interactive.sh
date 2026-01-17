# For images built/modified with SDM (contents copied to image during interactive phase)
# Copy contents to /boot/firmware/base_setup_sdm_interactive.sh and run during SDM interactive stage (already runs as root)

set_default_shell()
{
	dpkg-divert --remove --no-rename /usr/share/man/man1/sh.1.gz
	dpkg-divert --remove --no-rename /bin/sh
	ln -sf bash.1.gz /usr/share/man/man1/sh.1.gz
	ln -sf bash /bin/sh
	dpkg-divert --add --local --no-rename /usr/share/man/man1/sh.1.gz
	dpkg-divert --add --local --no-rename /bin/sh
	printf "%s\n" "Default shell set to bash"
}

create_users()
{
	mungeid=983
	slurmid=984
	groupadd -r -g $mungeid munge
	useradd -r -g munge -u $mungeid -d /var/lib/munge -s /sbin/nologin munge
	groupadd -r -g $slurmid slurm
	useradd -r -m -c "SLURM workload manager" -d /var/lib/slurm -u $slurmid -g slurm -s /bin/bash slurm
	printf "%s\n" "Munge/Slurm users added"
}

setup_slurm_dirs()
{
	mkdir -p /var/spool/slurm
    mkdir -p /var/log/slurm
	chown -R slurm:slurm /var/log/slurm
    chown -R slurm:slurm /var/spool/slurm
	printf "%s\n" "Slurm local directories created"
}

set_default_shell
create_users
setup_slurm_dirs
sed -i "s/rootwait/rootwait cgroup_enable=cpuset cgroup_memory=1 cgroup_enable=memory swapaccount=1 systemd.unified_cgroup_hierarchy=0 ipv6.disable=1/g" /boot/firmware/cmdline.txt
sed -i 's/#PermitRootLogin\ prohibit-password/PermitRootLogin\ no/g' /etc/ssh/sshd_config
sed -i "s/#PubkeyAuthentication yes/PubkeyAuthentication yes/g" /etc/ssh/sshd_config
touch /etc/cloud/cloud-init.disabled
sed -i "s/#FallbackNTP/FallbackNTP/g" /etc/systemd/timesyncd.conf
sed /etc/default/rpi-eeprom-update -i -e "s/^FIRMWARE_RELEASE_STATUS.*/FIRMWARE_RELEASE_STATUS=\"latest\"/"
read -p "Username: " usrname
echo "alias spo=\"sudo poweroff\"" >> /home/$usrname/.bashrc
echo "alias spr=\"sudo reboot\"" >> /home/$usrname/.bashrc
echo "alias lsb=\"sudo udevadm trigger; lsblk\"" >> /home/$usrname/.bashrc
mkdir -p /data/archive /data/backup /data/current /data/local
chown -R $usrname:$usrname /data/*
read -p "Interactive setup done, press any key to continue"
