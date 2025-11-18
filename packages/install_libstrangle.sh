# shellcheck disable=SC2034
REPO='https://gitlab.com/torkel104/libstrangle'
PROGRAM='libstrangle'
BUILD_DEPS=(gcc-multilib g++-multilib libx11-dev mesa-common-dev)

function get_version() {
  if [ -e /usr/local/lib/libstrangle/version ]; then
    cat "$PREFIX"/lib/libstrangle/version
  else
    return 1
  fi
}

function list_versions {
  # git::remote_ref "$REPO" tags
  echo 0273e318e3b0cc759155db8729ad74266b74cb9b
}

function checkout() {
  return 0
}

function configure() { return 0; }

function build() {
  make -j6
}

function install() {
  sudo make install
}

function clean() {
  make clean
}

function finish() {
  echo "$(version::parse "$VERSION_TAG")" >version
  sudo mv -f version "$PREFIX"/lib/libstrangle/version
}

function uninstall() {
  sudo rm -f "$PREFIX"/lib/libstrangle/version
  sudo make uninstall
}
