# rpi-home-cluster
RPi IOT cluster including NPU support

## Setup
- Image from SDM
```
sudo sh /boot/firmware/base_setup_sdm_firstboot.sh
```

- Image From Imager
  - Modify files in visible partition
  - Create custom.conf
  - Create hosts.txt
  - Download base_setup_sdm_interactive.sh to visible partition
  - Download base_setup_sdm_firstboot.sh to visible partition
```
sudo sh /boot/firmware/base_setup_sdm_interactive.sh
sudo sh /boot/firmware/base_setup_sdm_firstboot.sh
```
