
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
declare -A arr_camera=(
    [imx708]="Camera Module 3"
	[imx219]="Camera 2.1 + NoIR"
	[ov5647]="Camera 1.3 + ZeroCam + ZeroCam (Fisheye)"
)
pinum=$(hostname | tr -cd '[:digit:].')
pimodel=$(cat /sys/firmware/devicetree/base/model | cut -d " " -f3- | tr -d "\0")
pirev=$(cat /proc/cpuinfo | grep 'Revision' | awk '{print $3}' | sed 's/^1000//')
osarch=$(getconf LONG_BIT)
dirscr=$PWD # Directory of calling script

show_menu mnuMainFull # Show main menu

