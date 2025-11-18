# shellcheck disable=SC2034
REPO='https://github.com/mwh/dragon.git'
PROGRAM=dragon
BUILD_DEPS=(libgtk-3-dev)


function configure() { return 0 ; }


function build() { 
    make -j    
}


function install() {
    sudo make PREFIX=/usr/local install
}


function clean() {
    make clean
}


function finish() { return 0 ; }


function uninstall() {
    sudo make uninstall
}
