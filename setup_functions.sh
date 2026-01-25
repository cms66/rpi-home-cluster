# Simple/generic functions
show_menu()
# TODO replace number from last option with q
{
	declare -a arrMenuOptions=()
	declare -a arrMenuActions=()
	arg1=$1[@]
	arrFull=("${!arg1}")	
	for item in "${arrFull[@]}"; do # Populate Prompt/Action arrays from Full array
		arrMenuOptions+=("$(echo $item | cut -f 1 -d '#')")
		arrMenuActions+=("$(echo $item | cut -f 2 -d '#')")
	done
	while true; do # Print menu
		clear
		ind=0
		for opt in "${arrMenuOptions[@]}"; do
			if [[ $ind -eq 0 ]]; then				
				underline "${arrMenuOptions[0]} ($(hostname))" # Print underlined title
    				${arrMenuActions[$ind]}
			else
				tabs 4
				printf "%b\n" "$ind)\t$opt" # Print numbered menu option
			fi
			((ind=ind+1))
		done
		read -p "Select option: " inp
		# Process input
		if [[ ${#inp} -eq 0 ]]; then # user pressed enter or space
			read -p "No option selected, press enter to continue"
		else
  			if [[ ${inp,} = "q" ]] || [[ ${inp,} = "b" ]]; then # Q/q or B/b selected - last menu item
				break 2
			else
				if [[ "$inp" =~ ^[0-9]+$ ]] && [[ "$inp" -ge 1 ]] && [[ "$inp" -lt ${#arrMenuOptions[@]} ]]; then # integer in menu range
					${arrMenuActions[$inp]}
				else
					read -p "Invalid option $inp, press enter to continue"
     			fi
			fi
		fi	
	done
}

underline() # Print line with configurable underline character (defaults to "=")
{
	echo $1; for (( i=0; $i<${#1}; i=$i+1)); do printf "${2:-=}"; done; printf "\n";
}

show_system_summary()
{
	clear
	underline "System summary - $(hostname)" # Print underlined title
	printf "\nModel: $pimodel \n"
	printf "Revision: $pirev \n"
	printf "Architecture: $osarch \n"
	printf "Firmware: $(rpi-eeprom-update) \n"
	printf "\nMemory:\n$(free -mt) \n"
 	#udevadm trigger
	udevadm control --reload-rules
	printf "\nStorage:\n$(lsblk) \n"
	printf "\nDrive usage:\n"
 	df -h
  	printf "\nNetwork:\n$(nmcli dev status)\n"
	printf "\nFirewall\n"
	ufw status
	printf "Desktop: $(check_desktop)\n"
	read -p "Press enter to return to menu"
}

# Pull git updates and return to working directory
git_pull_setup()
{
  	gituser="$(cat /boot/firmware/custom.conf | grep gituser | cut -f 2 -d "=")"
  	gitrepo="$(cat /boot/firmware/custom.conf | grep gitrepo | cut -f 2 -d "=")"
  	gitpat="$(cat /boot/firmware/custom.conf | grep gitpat | cut -f 2 -d "=")"
  	cd /home/$usrname/.pisetup/$gitrepo
	giturl="https://$gitpat@github.com/$gituser/$gitrepo.git"
  	git pull $giturl
	update_source # Avoids Quit/Run menu system after update
	cd $OLDPWD
	if [[ $1 != "q" ]]; then
		read -p "Finished setup update, press enter to return to menu"
	fi
}

# Update system
update_system()
{
	apt-get -y update
	apt-get -y full-upgrade
 	update_firmware
	update_source
	read -p "Finished System update, press enter to return to menu"
}

get_subnet_cidr()
{
	wired="$(nmcli -t connection show --active | grep ethernet | cut -f 4 -d ":")"
	wifi="$(nmcli -t connection show --active | grep wireless | cut -f 4 -d ":")"
 	if [[ $wifi ]] && [[ $wired ]]; then # Multiple connections
		read -p "Use ethernet or wifi for setup? (e/w): " inp
		if [[ ${inp,} = "e" ]]; then
			dev=$wired
		elif [[ ${inp,} = "w" ]]; then
			dev=$wifi
		else
			printf "invalid option"
		fi
	else # Single connection
		dev="$wifi$wired" 
	fi
 	export localnet=$(nmcli -t device show $dev | grep "ROUTE\[1\]" | cut -f 2 -d "=" | tr -d '[:blank:]' | sed "s/,nh//")
	#printf "Device = $dev | localnet = $localnet\n"
}

check_pi_model()
{
	pimodel=$(cat /sys/firmware/devicetree/base/model | cut -d " " -f3- | tr -d "\0")
	pimodeltype=$(echo $pimodel | cut -d " " -f1)
	if [[ "$pimodeltype" =~ ^[0-9]+$ ]]; then # Integer so Pi series 1 - 5
		echo "Pi$pimodeltype"
	elif  [ $pimodeltype = "Compute" ]; then
		compnum=$(echo $pimodel | cut -d " " -f3)
		echo "CM$compnum"
	elif  [ $pimodeltype = "Zero" ]; then
		compnum=$(echo $pimodel | cut -d " " -f2)
		echo "Zero$compnum"
	fi
}

update_firmware()
{
	pimod=$(check_pi_model)
	if [ $pimod = "Pi5" ] || [ $pimod = "CM5" ] || [ $pimod = "Pi4" ] || [ $pimod = "CM4" ]; then # Model has Firmware
		printf "$pimod has Firmware\n"
		updfirm=$(sudo rpi-eeprom-update | grep BOOTLOADER | cut -d ":" -f 2 | tr -d '[:blank:]') # Check for updates
		if ! [ $updfirm = "uptodate" ]; then # Update available
			printf "Updating Firmware\n"
			sudo rpi-eeprom-update -a
		else
			printf "No Firmware update available\n"
		fi
	else
		printf "$pimod does not have Firmware\n"
	fi
	read -p "Firmware update processed, press enter to continue"
}

# TODO - Source setup shell scripts in same directory
update_source()
{
	#for file in $(find $(dirname -- "$0") -type f -name "setup_*.sh" ! -name $(basename "$0"));
	for file in $(find $usrpath/.pisetup/rpi-home-cluster -type f -name "setup_*.sh" ! -name $(basename "$0"));
	do
  		source $file;
	done
}

check_desktop()
{
	dskopts=$(update-alternatives --list x-window-manager | grep error)
	if [[ $? = 0 ]]; then # Desktop
		echo "$dskopts"
	else
		echo "$dskopts"
	fi
}

create_data_structure()
{
	# $1 = root path
	read -p "Create standard directory structure under $1? Y/N: " inp
	if [[ ${inp,} = "y" ]]; then
		mkdir -p $1
		cd $1
		mkdir -p bin docs images local other projects setup src video  
		cd $PWD
		chown -R $usrname:$usrname $1
		read -p "Directory structure done for $1, press enter to continue"
	fi
}

check_logs()
{
	read -p "Search for: " imp
	# System
	underline "System"
	#journalctl | grep $inp # Needs filter
	read -p "Press enter to continue"
	# Slurm
	underline "Slurm"
	#systemctl status slurmd.service
	read -p "Press enter to continue"
}

list_selection()
{
	# TODO
	# - add clear/add title to select
	# Args
	# 1 - Prompt
	# 2 - List Type (a/d/f/z)
	#		- Array
	#		- Directories
	#		- Files
	#		- Zpools
	# 3	- List root (for file/dir) or array

	# Populate list
	arrlist=()
	if [ $2 = "a" ]; then # Array
		arrin=$3[@]
		arrlist=("${!arrin}")
	elif [ $2 = "b" ]; then # Block device - TODO filter
		cmd="lsblk -A -d"
		while read item
		do
			arrlist+=( $(echo "$item" | cut -d ' ' -f 1) )			
		done < <($cmd)
		unset -v "arrlist[0]" # Remove first item = column titles
	elif [ $2 = "d" ]; then # Directories
		basedir=${3%/}
		cmd="find $basedir -maxdepth 1 -type d"
		while read item
		do
			arrlist+=( "$item" )			
		done < <($cmd)
		unset -v "arrlist[0]" # Remove first item = basedir
	elif [ $2 = "f" ]; then # Files
		basedir=${3%/}
		cmd="find $basedir -maxdepth 1 -type f"
		while read item
		do
			fname="$(basename -- $item)"
			arrlist+=( $fname )			
		done < <($cmd)
	elif [ $2 = "x" ]; then # Zpools - import
		zlist=$(zpool import | grep "pool:" | cut -d ":" -f 2 | tr -d '[:blank:]')
		arrlist+=( "$zlist" )
	elif [ $2 = "z" ]; then # Zpools - list Works for imported pools
		zlist=$(zpool list | tail -n +2 | cut -d " " -f 1)
		arrlist+=( "$zlist" )
	else
		read -p "Invalid type, press any key to continue"
		return 0
	fi
	arrlist+=( "Back|Quit" )
	
	# Show list and process selection
	COLUMNS=1
	PS3="Select $1: "
	select item in ${arrlist[@]}
	do
		#clear
		#underline "Options for $1" # Print underlined title
		if [[ $item = ${arrlist[-1]} ]] || [[ ${REPLY,} = "b" ]] || [[ ${REPLY,} = "q" ]]; then
			break 2 # Last menu item or /Q/q/B/b
		elif ! [[ $item = "" ]]; then # Valid selection
			echo "$item"
			break 2			
		else
			read -p "Last selection not valid, press enter to select again\n"
		fi
	done
}

check_package_status() # Takes package name and install (if needed) as arguments
{
	res=$(dpkg-query --show --showformat='${Status}' $1 2>&1 | grep "install"  | tr -d '[:blank:]')
	if [[ $res = "unknownoknot-installed" ]]; then # Not installed
		if [[ $2 = "y" ]]; then # Do install
  			printf "%s\n" "Installing $1"
			apt-get install -y -q $1
			echo "d"
		else
			echo "n"
		fi
	else
		echo "y"
	fi
}

# TESTING
#---------
test_func()
{
	#usrsel=$(list_selection "camera" a arr_camera) # Works
	#read -p "Selection = $usrsel, press enter to continue"
	usrsel=$(list_selection "ashift value" a arr_ashift)# | cut -d "-" -f1 | tr -d '[:blank:]'
	usrval = $(echo $usrsel | cut -d "-" -f1 | tr -d '[:blank:]')
	read -p "Selection = $usrsel : Val = $usrval"
	#usrsel=$(list_selection "drive" b) # Works in SDM
	#read -p "Selection = $usrsel, press enter to continue"
	#usrsel=$(list_selection "drive" b "by-id") # TODO
	#read -p "Selection = $usrsel, press enter to continue"	
	#usrsel=$(list_selection "directory" d /data/current) # Works
	#read -p "Selection = $usrsel, press enter to continue"
	#usrsel=$(list_selection "file" f /data/current/src) # Works
	#read -p "Selection = $usrsel, press enter to continue"
	#usrsel=$(list_selection "zpool" z) # Works
	#read -p "Selection = $usrsel, press enter to continue"
	#read -p "press enter to continue"
	#res=$(dpkg-query --show --showformat='${Status}' python3-picamera2 2>&1 | grep "install" | tr -d '[:blank:]')
	#printf "$res\n"
	#act=$(check_package_status python3-picamera2)
	#printf "$act\n"
	#read -p "press enter to continue"
}
