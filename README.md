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
- Setup SSH - Create user keys
- Setup NFS shares
    - System (/usr/local)
    - Data (/data/current)
- Setup SDM
-  

## Setup - Phase 3 (Client node)
- Setup SSH - Create user keys
- 
