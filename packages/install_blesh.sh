# shellcheck disable=SC2034
REPO="https://github.com/akinomyoga/ble.sh.git"
PROGRAM="ble.sh"
BUILD_DEPS=(gawk)
DEST=/usr/local


function get_version() {
    if [ -e "$DEST/share/blesh/version" ] ; then
        cat "$DEST/share/blesh/version"
    else
        return 1
    fi
}


function clone() {
    local repo=$1
    local directory=$2
    git clone --recursive "$repo" "$directory"
}


function checkout() {
    local tag=$1
    git fetch --tags --quiet && \
    git checkout "$tag" && \
    git submodule update --recursive --remote
}


function configure() { return 0; }


function build() {
    make
}


function install() {
    sudo make install DESTDIR="$DEST"
}


function clean() { return 0; }


function finish() { 
    # Add this lines at the top of .bashrc:
    # [[ $- == *i* ]] && source /path/to/blesh/ble.sh --noattach
    #
    # ... your bashrc settings come here....
    #
    # Add this line at the end of .bashrc:
    # [[ ${BLE_VERSION-} ]] && ble-attach

    mkdir -p "$HOME/.config/blesh"
    file::cp_safe blerc.template "$HOME/.config/blesh/init.sh"

    # write installed version to a file
    echo "$VERSION_TAG" > ./version
    sudo mv -f ./version "$DEST/share/blesh/version"
}


function uninstall() {
    # * Close all the ble.sh sessions (the Bash interactive sessions with ble.sh)
    # * Remove related user data. If you would like to keep them, 
    #   you can skip these steps.
    # * Remove the added lines in .bashrc.
    # * Remove blerc files (~/.blerc or ~/.config/blesh/init.sh) if any.
    # * Remove the state directory ~/.local/state/blesh if any.
    # * Remove the directory where ble.sh is installed.
    # * Remove the cache directory ~/.cache/blesh if any
    # * Remove the temporary directory /tmp/blesh if any
    not_implemented
}

