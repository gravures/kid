##
# Simple cargro install integration
#
# Source this file in your install script:
#   source ./bobs/__cargo_git_install_.sh
#
# and fill in the REPO and PROGRAMM variables.
# Check out will be handled by Cargo.
#
# REPO=''
# PROGRAM=''

LOCKED="--locked"

function configure() {
  rustup override set stable
  rustup update stable
}

function clone() { return 0; }

function checkout() { return 0; }

function build() { return 0; }

function install() {
  cargo install --git "$REPO" --tag "${VERSION_TAG}" "${PROGRAM}" ${LOCKED}
}

function clean() { return 0; }

function finish() {
  link::update "$HOME/.cargo/bin/$PROGRAM" "${PREFIX}/bin/${PROGRAM}"
}

function uninstall() {
  cargo uninstall "$PROGRAM"
  sudo unlink "${PREFIX}/bin/${PROGRAM}"
}
