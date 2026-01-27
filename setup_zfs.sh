# ZFS setup functions

install_zfs_local()
{
    apt-get -y install linux-headers-$(uname -r) zfs-dkms zfsutils-linux
    read -p "ZFS install done, press enter to continue" input
}

create_zfs_pool()
{
	read -p "Pool name: " poolname # Get pool name
	usropt=$(list_selection "ashift value" a arr_ashift) # Get ashift value
	if ! [[ $usropt = "" ]]; then # Valid option selected
		ashft=$(echo $usropt | cut -d "-" -f1 | tr -d '[:blank:]')
		read -p "ashift = $ashft"
	else
		read -p "Nothing selected"
		return 0
	fi
	usropt=$(list_selection "pool mode" a arr_poolmode) # Get pool mode
	if ! [[ $usropt = "" ]]; then # Valid option selected
		poolmode=$usropt
		read -p "poolmode = $poolmode"
	else
		read -p "Nothing selected"
		return 0
	fi
    # TODO
	#	- add drive selections from list (by ID not path)
	#	- add drive selections from list until done
	
	#drvlist=""
	drvsel=$(list_selection "disk by id" d /dev/disk/by-id)
	if ! [[ $drvsel = "" ]]; then # Valid option selected
		read -p "Drive = $drvsel"
	else
		read -p "Nothing selected"
		return 0
	fi
	#drvlist="${drvlist} ${drvsel}"
	#printf "Drive = $drvsel added\n"
	#printf "Drives = $drvlist added\n"
    #drvlist="/dev/disk/by-id/nvme-eui.343433314b9098850025384100000001 /dev/disk/by-id/nvme-eui.0000000625013207caf25b039a000594"
    #zpool create -f -o ashift=$ashft $poolname $poolmode $drvlist
	read -p "Pool $poolname created, press enter to continue" input
}

destroy_zfs_pool()
{
	pool=$(list_selection "zpool" z)
	zpool destroy $pool
    read -p "Press enter to continue" input
}

import_zfs_pool()
{
	pool=$(list_selection "zpool" x)
	if [[ $pool = "" ]]; then
		read -p "No pool to import, press enter to continue"
	else
		read -p "Import $pool ?(y/n): " inp
		if [[ ${inp,} = "y" ]]; then
			zpool import -f $pool
		fi
	fi
}

set_zfs_pool_mount()
{
	pool=$(list_selection "zpool" z)
	read -p "Mount point: " inp
	mntpoint=${inp%/}
	zfs set mountpoint=$mntpoint $pool
}

create_zfs_dataset()
{
	read -p "TODO, Press enter to continue" input
}

check_zpool_status()
{
	pool=$(list_selection "zpool" z)
	zpool status $pool
	zfs get compression $pool
    read -p "Press enter to continue" input
}

select_zpool()
{
	PS3="Select Pool: "
	select pool in $(zpool list | tail -n +2 | cut -d " " -f 1)
	do
		if [[ $pool != "" ]]
		then
			echo "$pool"
			break
		fi
	done
}
