# shellcheck disable=SC2034
REPO='https://codeberg.org/dnkl/foot.git'
PROGRAM='foot'
DEST=/usr/local
RUNTIME_DEPS=(libfcft4 libfontconfig1 libpixman-1-0 libutf8proc2 libwayland-client0 libwayland-cursor0 libxkbcommon0 libfreetype6 libutf8proc2 foot-terminfo)
BUILD_DEPS=(libfreetype6-dev libutf8proc-dev libpixman-1-dev libxkbcommon-dev)

function list_versions {
  git::remote_ref "$REPO" tags
}

function get_latest_version() {
  local tag
  tag=$(git::remote_ref "$REPO" tags 0)
  tag="${tag#"refs/tags/"}"
  echo "${tag%^\{\}}"
}

function configure() {
  mkdir -p build/release
  cd build/release || exit 1
  export CFLAGS="$CFLAGS -O3"
  meson --buildtype=release --prefix=$DEST -Db_lto=true ../..
}

function build() {
  cd build/release || exit 1
  ninja
  ninja test
}

function install() {
  cd build/release || exit 1
  sudo ninja install
}

function clean() {
  cd build/release || exit 1
  ninja clean
}

function finish() { return 0; }

function uninstall() {
  cd build/release || exit 1
  sudo ninja uninstall
}
