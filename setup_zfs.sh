# ZFS setup functions

install_zfs_local()
{
    apt-get -y install linux-headers-$(uname -r) zfs-dkms zfsutils-linux
    read -p "ZFS install done, press enter to continue" input
}

create_zfs_pool()
{
	declare -a blksize=(
[0]=football
[1]=cricket
[2]=hockey
[3]=basketball
)

#ashft=${blksize[@]}"
ashft=$(select_list "${blksize[@]}" "Block size")
read -p "Shift: $ashft" inp
	read -p "Mount point: " inp
	mntpoint=${inp%/}
	# TODO - provide select from list for block size
    ashft=12 # Block size = 4K
    read -p "Pool name: " poolname # Get pool name
	# TODO - provide select from list for pool mode
    poolmode="mirror"
    # TODO add drive selections from list (by ID not path)
	drvlist=""
	drvsel=$(select_list "/dev/disk/by-id/" "Drive") # args- 1 = path, 2 = prompt
	drvlist="${drvlist} ${drvsel}"
	printf "Drive = $drvsel added\n"
	printf "Drives = $drvlist added\n"
    #drvlist="/dev/disk/by-id/nvme-eui.343433314b9098850025384100000001 /dev/disk/by-id/nvme-eui.0000000625013207caf25b039a000594"
    #zpool create -f -m $mntpoint -o ashift=$ashft $poolname $poolmode $drvlist
	read -p "Pool $poolname created, press enter to continue" input
}

destroy_zfs_pool()
{
    pool=$(select_zpool)
	zpool destroy $pool
    read -p "Press enter to continue" input
}

create_zfs_dataset()
{
	read -p "TODO, Press enter to continue" input
}

check_zpool_status()
{
    pool=$(select_zpool)
	zpool status $pool
	zfs get compression $pool
    read -p "Press enter to continue" input
}

select_zpool()
{
	PS3='Select Pool: '
	select pool in $(zpool list | tail -n +2 | cut -d " " -f 1)
	do
		if [[ $pool != "" ]]
		then
			echo "$pool"
			break
		fi
	done
}
