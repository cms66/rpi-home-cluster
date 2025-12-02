# ZFS setup functions

install_zfs_local()
{
    apt-get install linux-headers-$(uname -r) zfs-dkms zfsutils-linux
}

list_zfs_pools()
{
    printf "TODO\n"
}
