if # FIXME: adapt to new installer

# curl -sS https://starship.rs/install.sh | sh -s -- -b /usr/local/bin

command_exists () {
    command -v $1 >/dev/null 2>&1;
}

install_starship(){
    if command_exists starship; then
        echo "Starship already installed"
        return
    fi

    if ! curl -sS https://starship.rs/install.sh | sh ; then
        echo -e "${RED}Something went wrong during starship install!${RC}"
        exit 1
    fi
}

