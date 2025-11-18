# shellcheck disable=SC2034
TARGET_SUFFIX=deb
RELEASE_PATTERN=
RELEASE_EXCLUDE_PATTERN=

# shellcheck source=/usr/local/lib/bashlib/string.sh
source "/dev/null"
# shellcheck source=../bob
source "/dev/null"

function clone() { return 0; }
function configure() { return 0; }
function build() { return 0; }
function clean() { return 0; }
function finish() { return 0; }

function archive_release_target_name() {
  not_implemented
}

function checkout() {
  local target_url

  target_url=$(find_github_release_target "${RELEASE_PATTERN}" "${RELEASE_EXCLUDE_PATTERN}") &&
    checkout_release_target "$target_url" clean false # false to not unroll archive
}

function install() {
  sudo apt install ./"$(archive_release_target_name)"
}

function uninstall() {
  sudo apt remove ./"$(archive_release_target_name)"
}
