#!/bin/bash
if # FIXME: adapt to new installer

# shellcheck disable=SC2034
REPO="https://github.com/alacritty/alacritty"
PROGRAM="alacritty"
BUILD_DIR="$WORKING_DIR/$PROJECT"
BUILD_DEPS=(libfreetype6-dev libfontconfig1-dev libxcb-xfixes0-dev libxkbcommon-dev scdoc)


function configure() {
    rustup override set stable && rustup update stable
}


function build() {
    cargo build --release
}


function install() {
    # install system wide
    sudo cp target/release/alacritty /usr/local/bin

    # deskktop entry
    sudo cp extra/logo/alacritty-term.svg /usr/share/pixmaps/Alacritty.svg
    sudo desktop-file-install extra/linux/Alacritty.desktop
    sudo update-desktop-database

    # terminfo
    sudo tic -xe alacritty,alacritty-direct extra/alacritty.info

    # Man pages
    sudo mkdir -p /usr/local/share/man/man1
    sudo mkdir -p /usr/local/share/man/man5
    scdoc < extra/man/alacritty.1.scd | gzip -c | sudo tee /usr/local/share/man/man1/alacritty.1.gz > /dev/null
    scdoc < extra/man/alacritty-msg.1.scd | gzip -c | sudo tee /usr/local/share/man/man1/alacritty-msg.1.gz > /dev/null
    scdoc < extra/man/alacritty.5.scd | gzip -c | sudo tee /usr/local/share/man/man5/alacritty.5.gz > /dev/null
    scdoc < extra/man/alacritty-bindings.5.scd | gzip -c | sudo tee /usr/local/share/man/man5/alacritty-bindings.5.gz > /dev/null

    # Bash completion
    sudo mkdir -p /usr/local/etc/bash_completion
    sudo cp extra/completions/alacritty.bash /usr/local/etc/bash_completion
}


function clean() {
    cargo clean
}


function finish() {
    echo "add following line to your .bashrc for shell completion:"
    echo "source /usr/local/etc/bash_completion/alacritty.bash"
    echo ""
    echo "To install the completions for fish, from inside the fish shell, run:"
    echo "mkdir -p \$fish_complete_path[1]"  
    echo "cp extra/completions/alacritty.fish \$fish_complete_path[1]/alacritty.fish"
}


function uninstall() {
    not_implemented
}
