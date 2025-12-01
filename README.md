# rpi-home-cluster
RPi IOT cluster including NPU support

## Setup
- Image from SDM
```
sudo sh /boot/firmware/base_setup_sdm_firstboot.sh
```

- Image From Imager
  - Modify files in visible partition (avoid windows newlines)
  - Create custom.conf (populate correct values)
  - Create hosts.txt (populate correct values)
  - Download base_setup_imager.sh
  - Download base_setup_sdm_interactive.sh
  - Download base_setup_sdm_firstboot.sh
```
sudo sh /boot/firmware/base_setup_imager.sh
sudo sh /boot/firmware/base_setup_sdm_interactive.sh
sudo sh /boot/firmware/base_setup_sdm_firstboot.sh
```
