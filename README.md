# rpi-home-cluster
RPi IOT cluster including NPU support

## Setup - Phase -1 (All nodes)
- Image from SDM
```
sudo bash /boot/firmware/base_setup_sdm_firstboot.sh
```

- Image From Imager
    - Modify files in visible partition (avoid windows newlines)
    - Create custom.conf (populate correct values)
    - Create hosts.txt (populate correct values)
    - Download base_setup_imager.sh
    - Download base_setup_sdm_interactive.sh
    - Download base_setup_sdm_firstboot.sh
```
sudo bash /boot/firmware/base_setup_imager.sh
sudo bash /boot/firmware/base_setup_sdm_interactive.sh
sudo bash /boot/firmware/base_setup_sdm_firstboot.sh
```
## Setup - Phase 2 (Head node)
- Setup SSH - Create user keys (exit/login to test/apply)
- Setup NFS shares
    - System (/usr/local)
    - Data (/data/current)
- Install applications - Server
    - SDM
    - Environment Modules
    - OpenCV
    - Munge
    - Slurm
    - OpenMPI

## Setup - Phase 3 (Client node)
- Setup SSH - Create user keys (exit/login to test/apply)
- Setup NFS mounts
    - Head node - System
    - Head node - Data
- Install applications - Client
    - SDM
    - Environment Modules
    - OpenCV
    - Munge
    - Slurm

## Setup - Phase 4 (Node/hardware specific)
- Set PCIe gen 3 for Pi5 and CM5 models
- Drive management/ZFS
- CSI Camera
- USB Camera
- GPIO
- GPS
- NPU
    - Hailo
- I2C
- Stepper motor control
- USB Robotic arm
