# Setup Environment Modules

install_modules_local()
{
    git clone https://github.com/envmodules/modules.git
    cd modules
    ./configure --prefix=/usr/local
    read -p "Environment Modules install done, press enter to continue" input
}

