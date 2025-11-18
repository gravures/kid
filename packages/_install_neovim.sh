# shellcheck disable=SC2034

REPO='https://github.com/neovim/neovim.git'
PROGRAM='neovim'
BUILD_DEPS=()
RUNTIME_DEPS=()

source ./dist/packages/__tarball_github_install__.sh

TARGET_SUFFIX='tar.gz'
RELEASE_PATTERN='linux-x86_64'
RELEASE_EXCLUDE_PATTERN=''

function archive_release_target_name() {
  # nvim-linux-x86_64.tar.gz
  echo "${PROGRAM}-$(version::parse "$VERSION_TAG")"
}

function install() {
  (
    cd "$(archive_release_target_name)" &&
      # link::update "$(pwd)"/bin/"${PROGRAM}" /usr/local/bin/${PROGRAM}
      sudo cp "$(pwd)"/bin/${PROGRAM} ${PREFIX}/bin/${PROGRAM} &&
      sudo
  )
}

function uninstall() {
  rm -r "$(archive_release_target_name)" &&
    sudo rm /usr/local/bin/${PROGRAM}
}
