# ZFS setup functions

install_zfs()
{
  apt-get install linux-headers-$(uname -r) zfs-dkms zfsutils-linux
}

