# shellcheck disable=SC2034
REPO='https://github.com/jstkdng/ueberzugpp.git'
PROGRAM=ueberzugpp
BUILD_DEPS=(libssl-dev libvips-dev libsixel-dev libchafa-dev libtbb-dev libxcb-image0-dev libxcb-res0-dev libecm-dev extra-cmake-modules wayland-protocols)
RUNTIME_DEPS=(libvips libsixel1 libchafa0)


function configure() {
    mkdir -p build
    cmake -DCMAKE_BUILD_TYPE=Release -DENABLE_X11=ON -DENABLE_WAYLAND=ON -DENABLE_OPENCV=OFF -DENABLE_TURBOBASE64=OFF -DCMAKE_INSTALL_PREFIX=/usr/local -S ./ -B build
}


function build() {
    cmake --build build
}


function install() {
    sudo cmake --install build 
}


function clean() {
    cmake --build build --target clean 
}


function finish() {
    return 0
}


function uninstall() {
    cat build/install_manifest.txt | sudo xargs rm
}
