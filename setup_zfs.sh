# ZFS setup functions

install_zfs_local()
{
    apt-get -y install linux-headers-$(uname -r) zfs-dkms zfsutils-linux
    read -p "ZFS install done, press enter to continue" input
}

create_zpool()
{
    # TODO user input
    mntpoint="/data/backup/cluster"
    ashft=12 # Block size = 4K
    poolname="nvme250-cluster"
    poolmode="mirror"
    # TODO add drive selections from list (by ID not path)
    drvlist="/dev/disk/by-id/nvme-Lexar_SSD_NM620_256GB_QB7207R004081P1109 /dev/disk/by-id/ nvme-PM981_NVMe_Samsung_256GB__S443NA1K909885"
    zpool create -f -m $mountpoint -o ashift=$ashft $poolname $poolmode $drvlist
}

check_zpool_status()
{
    zpool status $(select_zpool)
    read -p "Press enter to continue" input
}

select_zpool()
{
	PS3='Select Pool: '
	select pool in $(zpool list)
	do
		if [[ $pool != "" ]]
		then
			echo "$pool"
			break
		fi
	done
}
