#!/usr/bin/env bash
if # FIXME: adapt to new installer

# Setup Build directory
CWD=$(pwd)
BUILD_DIR="$HOME/DEV/BUILD/"
# REPO='None'

function get_sources() {
    # Setup Build directory
    mkdir -p "$BUILD_DIR" && "cd $BUILD_DIR" || return 1
    # Clone/Update repo
    cd scribus-1.6.1 || return 1
}

function install_dependencies(){
    # runtime dependencies
    sudo aptitude install cmake pkg-config libpodofo0.9.8 libpodofo-utils python3-pil libgraphicsmagick++-q16-12 adwaita-qt adwaita-qt6
    BUILD_DEPS="qtbase5-dev qtdeclarative5-dev qttools5-dev qttools5-dev-tools libcairo2-dev libcups2-dev libfontconfig1-dev libfreetype6-dev libharfbuzz-dev liblcms2-dev libpng-dev libtiff5-dev libxml2-dev libboost-dev libhunspell-dev libpodofo-dev libpoppler-dev libpoppler-cpp-dev libpoppler-private-dev python3-dev libgraphicsmagick++-dev librevenge-dev libcdr-dev libpagemaker-dev libmspub-dev libqxp-dev libvisio-dev libzmf-dev libfreehand-dev"
    sudo aptitude install "$BUILD_DEPS"
}

function build() {
    # configure
    cmake . -DCMAKE_INSTALL_PREFIX:PATH=/opt/scribus -DWANT_GRAPHICSMAGICK=1
    # Building
    make -j6
}

function install() {
    sudo make install
}

function clean() {
    echo "Cleaning build directory..."
    make clean
    sudo aptitude remove "$BUILD_DEPS"
}

function finish() {
    cd "$CWD" || return 1
}

get_sources && \
install_dependencies && \
build && \
install && \
clean && \
finish
