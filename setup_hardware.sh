# Hardware setup functions

setup_pcie()
{
	# Enable
 	echo "dtparam=pciex1" >> /boot/firmware/config.txt
	echo "dtparam=pciex1_gen=3" >> /boot/firmware/config.txt
}
