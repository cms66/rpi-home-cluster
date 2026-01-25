# Declare menus
# - Format <Menu item>#<Function + args>
# - Option 0 used for menu title

declare -a mnuMainFull=(
"Setup - Main menu#"
"Hardware#show_menu mnuHardwareFull"
"NFS#show_menu mnuNFSFull"
"ZFS#show_menu mnuZFSFull"
"Cluster#show_menu mnuClusterFull"
"Modules#show_menu mnuModulesFull"
"OpenCV#show_menu mnuOpenCVFull"
"SDM#show_menu mnuSDMFull"
"Update setup#git_pull_setup"
"Update system#update_system"
"System summary#show_system_summary"
"SSH keys#show_menu mnuSSHFull"
"Check logs#check_logs"
"Test#test_func"
"Data management#show_menu mnuDataFull"
"Quit#break 2")

declare -a mnuHardwareFull=(
"Setup - Hardware menu#"
"PCIe#setup_pcie"
"Camera - CSI#setup_camera_csi"
"Camera - USB#setup_camera_usb"
"I2C#setup_i2c"
"Python - USB#setup_python_usb"
"GPS#setup_gps_pa1010D"
"HC-SR04#setup_hcsr04"
"Hailo-8#setup_hailo"
"Back#break 2")

declare -a mnuNFSFull=(
"Setup - NFS menu#"
"Install - NFS - Server#install_nfs_server"
"Add NFS local export#add_nfs_local"
"Add NFS remote mount#add_nfs_remote"
"Back#break 2")

declare -a mnuClusterFull=(
"Setup - Cluster menu#"
"Setup - Munge - Server#setup_munge_server"
"Setup - Munge - Client#setup_munge_client"
"Install - Cluster - Dependencies#install_cluster_deps"
"Install - Server - Plugins#install_server_plugins"
"Install - Slurm - Server#install_slurm_server"
"Install - Slurm - Client#install_slurm_client"
"Install - OpenMPI - Server#install_openmpi_server"
"Install - MPI4py - Server#install_mpi4py_server"
"Back#break 2")

declare -a mnuOpenCVFull=(
"Setup - OpenCV menu#"
"Install - Server#install_opencv_server"
"Install - Client#install_opencv_client"
"Back#break 2")

declare -a mnuSDMFull=(
"Setup - SDM menu#init_sdm"
"Install - SDM - Server#install_sdm_server"
"Install - SDM - Client#install_sdm_client"
"Download latest images#download_latest_os_images"
"Modify image#modify_sdm_image"
"Burn image#burn_sdm_image"
"Explore image#explore_sdm_image"
"Edit configuration#edit_sdm_config"
"Show configuration#show_sdm_config"
"Back#break 2")

declare -a mnuSSHFull=(
"Setup - SSH menu#"
"Create user keys#create_user_ssh_keys"
"Copy user key to host#copy_user_ssh_keys"
"Remove host from known hosts#delete_node_from_known_hosts"
"Back#break 2")

declare -a mnuZFSFull=(
"Setup - ZFS menu#"
"Install ZFS#install_zfs_local"
"Create Pool#create_zfs_pool"
"Destroy Pool#destroy_zfs_pool"
"Import Pool#import_zfs_pool"
"Set Pool mount#set_zfs_pool_mount"
"Check Pool status#check_zpool_status"
"Back#break 2")

declare -a mnuModulesFull=(
"Setup - Modules menu#"
"Install Modules - Server#install_modules_server"
"Install Modules - Client#install_modules_client"
"Back#break 2")

declare -a mnuDataFull=(
"Setup - Data management menu#"
"Create rsync cron job#create_rsync_cron_job"
"Back#break 2")
#---------------------------------------------
declare -a arr_ashift=(
"0#Auto"
"9#512b"
"10#1k"
"11#2k"
"12#4k"
"13#8k"
"14#16k"
"15#32k"
"16#64k")

declare -a arr_poolmode=(
"file"
"disk"
"mirror"
"raidz"
"raidz1"
"raidz2"
"raidz3"
"log"
"cache"
"spare")
