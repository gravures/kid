# shellcheck disable=SC2034
REPO='https://github.com/cdobrich/btnx-config.git'
PROGRAM=btnx-config
BUILD_DEPS=(libdaemon-dev libglade2-dev libgtk2.0-dev)
DEST=$PREFIX

function get_version() {
  local program=$1
  command -V "$program" >/dev/null 2>&1
  if [ $? -gt 0 ]; then
    return 1
  else
    cat "$DEST"/share/$PROGRAM/version
  fi
}

function list_versions {
  git ls-remote --sort version:refname $REPO
}

function get_latest_version() {
  # no version tag at all
  git ls-remote --sort version:refname $REPO | grep HEAD | cut -f1
}

function checkout() {
  git checkout HEAD
}

function configure() {
  ./configure
}

function build() {
  make -j8
}

function install() {
  sudo make install
}

function clean() {
  make clean
}

function finish() {
  version::parse "$VERSION_TAG" >version
  sudo mkdir -p "$DEST"/share/$PROGRAM/
  sudo mv -f version "$DEST"/share/$PROGRAM/version
}

function uninstall() {
  sudo make uninstall
  sudo rm -f "$DEST"/share/$PROGRAM/version
}
