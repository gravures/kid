# shellcheck disable=SC2034
source ./dist/packages/__deb_pkg_github_install__.sh
REPO='https://github.com/cpg314/ltapiserv-rs.git'
PROGRAM='ltapiserv-rs'
BUILD_DEPS=()
RUNTIME_DEPS=()
RELEASE_PATTERN="amd64.${TARGET_SUFFIX}"
RELEASE_EXCLUDE_PATTERN="musl"

function archive_release_target_name() {
  echo "${PROGRAM}_$(version::parse "$VERSION_TAG")-1_amd64.${TARGET_SUFFIX}"
}
