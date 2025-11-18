# shellcheck disable=SC2034
REPO='https://github.com/ghostty-org/ghostty.git'
PROGRAM='ghostty'
RUNTIME_DEPS=()
BUILD_DEPS=(libgtk-4-dev libadwaita-1-dev)
TARBALL_SUFFIX='tar.gz'

function list_versions {
  git::remote_ref "$REPO" tags
}

function get_latest_version() {
  local tag
  tag=$(git::remote_ref "$REPO" tags 0)
  tag="${tag#"refs/tags/"}"
  echo "${tag%^\{\}}"
}

function source_tarball_name() {
  # ghostty-VERSION
  echo "${PROGRAM}-$(version::parse "${VERSION_TAG}")"
}

function clone() { return 0; }

function checkout() {
  # release.files.ghostty.org/VERSION/ghostty-VERSION.tar.gz
  local host='https://release.files.ghostty.org'
  local target_url

  target_url="${host}/$(version::parse "${VERSION_TAG}")/$(source_tarball_name).${TARBALL_SUFFIX}"

  # checkout_release_target "${target_url}" clean true # true to unroll archive
}

function configure() {
  link::update /usr/include/asm-generic /usr/include/asm
}

function build() {
  (
    cd "$(source_tarball_name)" &&
      zig build -p "${HOME}/.local" -Doptimize=ReleaseFast
  )
}

function install() { return 0; }

function clean() {
  (
    cd "$(source_tarball_name)" &&
      rm -rf zig-out &&
      rm -rf .zig-cache
  )
}

function finish() {
  sudo rm /usr/include/asm
}

function uninstall() {
  rm ${HOME}/.local/bin/${PROGRAM}
}
