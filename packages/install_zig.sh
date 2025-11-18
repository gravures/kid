# shellcheck disable=SC2034
REPO='https://github.com/ziglang/zig.git'
PROGRAM='zig'
BUILD_DEPS=()
RUNTIME_DEPS=()

TARGET_SUFFIX='tar.xz'
RELEASE_PATTERN='linux-x86_64'
RELEASE_EXCLUDE_PATTERN=''

# shellcheck source=/usr/local/lib/bashlib/string.sh
source "/dev/null"
# shellcheck source=../bob
source "/dev/null"

function clone() { return 0; }
function configure() { return 0; }
function build() { return 0; }
function clean() { return 0; }
function finish() { return 0; }

function get_version() {
  local program=$1
  program::version "$program" "version"
  return $?
}

function archive_release_target_name() {
  # zig-linux-x86_64-0.14.0
  echo "${PROGRAM}-${RELEASE_PATTERN}-$(version::parse "${VERSION_TAG}")"
}

function checkout() {
  local host='https://ziglang.org/download'
  local target_url

  target_url="${host}/$(version::parse "${VERSION_TAG}")/$(archive_release_target_name).${TARGET_SUFFIX}"

  checkout_release_target "${target_url}" clean true # true to unroll archive
}

function install() {
  sudo mv "$(archive_release_target_name)" "${PREFIX}" &&
    link::update "${PREFIX}/$(archive_release_target_name)/${PROGRAM}" "${PREFIX}/bin/${PROGRAM}"
}

function uninstall() {
  sudo rm -r "${PREFIX}/$(archive_release_target_name)"
  sudo rm "${PREFIX}/bin/${PROGRAM}"
}
