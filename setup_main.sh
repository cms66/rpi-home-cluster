
# Entry point for bash based management system

# Error handling
set -e
# Error handler
handle_error()
{
	read -p "Error: $(caller) : ${BASH_COMMAND}"
}
# Set the error handler to be called when an error occurs
trap handle_error ERR

# Source setup shell scripts in same directory
for file in $(find $(dirname -- "$0") -type f -name "setup_*.sh" ! -name $(basename "$0"));
do
  source $file;
done

# Variables
repo="rpi-home-cluster"
usrname=$(logname) # Script runs as root
usrpath="/home/$usrname"
defsysdir="/usr/local"
defdatadir="/data"
#declare -a arr_camera=("imx708" "imx219" "ov5647")
declare -a arr_camera=$(cat /boot/firmware/custom.conf | grep cams | cut -d "=" -f 2)
pinum=$(hostname | tr -cd '[:digit:].')
pimodel=$(cat /sys/firmware/devicetree/base/model | cut -d " " -f3- | tr -d "\0")
pirev=$(cat /proc/cpuinfo | grep 'Revision' | awk '{print $3}' | sed 's/^1000//')
osarch=$(getconf LONG_BIT)
dirscr=$PWD # Directory of calling script

show_menu mnuMainFull # Show main menu

