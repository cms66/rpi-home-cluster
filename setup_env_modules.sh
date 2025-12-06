# Setup Environment Modules

install_modules_local()
{
    apt-get -y install tcl tcl-dev environment-modules
    #git clone https://github.com/envmodules/modules.git
    #cd modules
    #./configure --prefix=/usr/local
    #make
    #make install
    # Modules initialization
    #cd $usrpath
	#rm -rf modules*
    read -p "Environment Modules install done, press enter to continue" input
}

