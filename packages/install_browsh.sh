# shellcheck disable=SC2034
source ./dist/packages/__deb_pkg_github_install__.sh

REPO='https://github.com/browsh-org/browsh.git'
PROGRAM=browsh
RELEASE_PATTERN="linux_amd64.${TARGET_SUFFIX}"

function archive_release_target_name() {
  echo "$PROGRAM"_"$(version::parse "$VERSION_TAG")"_"$RELEASE_PATTERN"
}
