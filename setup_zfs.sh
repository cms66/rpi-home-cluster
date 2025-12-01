# ZFS setup functions

install_zfs()
{
apt-get install linux-headers-$(uname -r) zfs-dkms zfsutils-linux
read -p "ZFS Server setup done, press any key to continue" input 
}

# Create Pool
create_pool()
{
  
}
