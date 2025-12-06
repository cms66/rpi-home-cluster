# Setup Environment Modules

install_modules_local()
{
    apt-get -y install tcl sphinx m4 autoconf automake autopoint
    git clone https://github.com/envmodules/modules.git
    cd modules
    ./configure --prefix=/usr/local
    make
    make install
    # Modules initialization
    read -p "Environment Modules install done, press enter to continue" input
}

