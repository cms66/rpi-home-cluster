# Hardware setup functions for single device
# - TODO 
# - Optimized for model
# - Connected hardware

setup_pcie()
{
	# Enable Gen 3 - Check for Pi 5/CM5
	if [ $(check_pi_model) = "Pi5" ] || [ $(check_pi_model) = "CM5" ]; then # PCIe available
		if [[ -z $(cat /boot/firmware/config.txt | grep  "dtparam=pciex1_gen=3") ]]; then # Gen 3 not set
			echo "dtparam=pciex1" >> /boot/firmware/config.txt
			echo "dtparam=pciex1_gen=3" >> /boot/firmware/config.txt
			read -p "PCIe Gen 3 enabled (reboot required), press enter to continue"
		else
			read -p "PCIe Gen 3 already enabled, press enter to continue"
		fi
	else
		read -p "PCIe not available, press enter to continue"
		return 0
	fi
}

setup_camera_csi()
{
	# Check if picamera2 installed
	pycam=$(dpkg-query --show --showformat='${Status}' python3-picamera2 2>&1 | grep "installed" | head -c -1)
	if ! [[ $pycam = "install ok installed" ]]; then
		apt-get -y install python3-picamera2 --no-install-recommends
	fi
	# Check for camera - auto detect
	camcheck=$(rpicam-hello --list-cameras 2>&1)
	if [[ $camcheck = "No cameras available!" ]]; then
		printf "Camera auto detected = NO\n"
	else
		printf "Camera auto detected = YES\n"
		printf "$(rpicam-hello --list-cameras | grep "0 :" | cut -d " " -f 3)\n"
	fi
	pimod=$(check_pi_model) # Check RPi model (CM5 dual camera and autodetect doesn't work)
	if [ $pimod = "CM5" ]; then
		cam5=true
		printf "CM5 = YES\n"
		printf "${arr_camera[*]}\n"
		update_cam_config
	else
		cam5=false
		printf "CM5 = NO\n"
	fi
	read -p "CSI camera setup done, press enter to continue"
}

update_cam_config()
{
	conf=$(cat /boot/firmware/config.txt | grep "#Compute Module Cameras")
	if ! [ $conf = "#Compute Module Cameras" ]; then # First run
		echo "#Compute Module Cameras" >> /boot/firmware/config.txt
		for i in ${!arr_camera[@]}; do # Output camera options to config.txt
	  		echo "#${arr_camera[$i]},cam0" >> /boot/firmware/config.txt
			echo "#${arr_camera[$i]},cam1" >> /boot/firmware/config.txt
		done
	fi
	return 0
}

setup_camera_csi_old()
{
	pimod=$(check_pi_model) # Check RPi model (Pi5/CM5 dual camera and autodetect doesn't work)
	if [ $pimod = "Pi5" ] || [ $pimod = "CM5" ]; then
		cam5=true
	else
		cam5=false
	fi
	# Check if camera setup has been done
	if [ ! -e /etc/udev/rules.d/raspberrypi.rules ]; then # Run once
    	apt-get -y install python3-picamera2 --no-install-recommends
		# Fix non-sudo access
    	echo "SUBSYSTEM==\"dma_heap\", GROUP=\"video\", MODE=\"0660\"" >> /etc/udev/rules.d/raspberrypi.rules
		if [ $cam5 = true ]; then
			update_cam_config
		fi
	fi
	if [ $cam5 = true ]; then
		setup_camera_csi_pi5
	else # Autodetect
		cam=$(rpicam-hello --list-cameras 2>&1)
		if [[ "$cam" =~ "No cameras available" ]]; then
      		read -p "No cameras detected, press enter to continue"
			return 0
		else
			printf "\n$cam\n"
      		read -p "Camera available, press enter to continue"
		fi
	fi
    #udevadm control --reload-rules && udevadm trigger
	read -p "CSI Camera setup done, press enter to continue"
}

setup_camera_csi_pi5()
{
	# TODO - use list_selection function
	underline "Pi 5 CSI setup" # Print underlined title
	read -p "Cam/DSI interface (0/1): " camif # Get Camera interface
	if [ $camif = "0" ] || [ $camif = "1" ]; then # Valid interface
		printf "Camera models available\n"
		for i in ${!arr_camera[@]}; do
  			echo "$i - ${arr_camera[$i]}"
		done
		read -p "Select Camera: " camid
		cams=$(cat /boot/firmware/config.txt | grep "cam$camif")
		usercam=$(cat /boot/firmware/config.txt | grep "${arr_camera[$camid]},cam$camif")
		for cam in $cams; do # Disable camera models on selected interface
			if [ ! ${cam:0:1} = "#" ]; then # Disable
				sed -i "s/$cam/#$cam/g" /boot/firmware/config.txt
			fi
		done
		sed -i "s/$usercam/${usercam:1}/g" /boot/firmware/config.txt # Enable selected camera
		printf "Camera: ${arr_camera[$camid]} enabled on CSI $camif\n"
	else
		read -p "Not a valid interface, press enter to continue"
		return 0
	fi
}

setup_camera_usb()
{
	read -p "Function not yet available, press enter to continue"
}

setup_i2c()
{
	apt-get -y install i2c-tools python3-smbus gpiod
	sed -i 's/#dtparam=i2c_arm=on/dtparam=i2c_arm=on/g' /boot/firmware/config.txt
 	echo "i2c-dev" >> /etc/modules-load.d/i2c-dev.conf
	read -p "I2C setup done, press enter to continue"
}

setup_python_usb()
{
	source $usrpath/.venv/bin/activate
	pip install pyusb
	cp -r .venv/lib/python3.13/site-packages/pyusb* /usr/lib/python3/dist-packages/
	cp -r .venv/lib/python3.13/site-packages/usb* /usr/lib/python3/dist-packages/
	read -p "Python - USB setup done, press enter to continue"
}

setup_gps_pa1010D()
{
	source $usrpath/.venv/bin/activate
	pip install pa1010d
	deactivate
	cp -r .venv/lib/python3.13/site-packages/pynmea2* /usr/lib/python3/dist-packages/
	cp -r .venv/lib/python3.13/site-packages/pa1010d* /usr/lib/python3/dist-packages/
	read -p "GPS - PA1010D setup done, press enter to continue"
}

setup_hailo()
{
	apt-get -y install hailo-all
	read -p "Hailo setup done, press enter to continue"
}
