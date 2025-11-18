# shellcheck disable=SC2034
REPO='https://github.com/ltex-plus/ltex-ls-plus.git'
PROGRAM='ltex-ls-plus'
BUILD_DEPS=(maven)

function configure() { return 0; }

function build() {
  mkdir bin &&
    link::update /usr/bin/python3 "$(pwd)"/bin/python &&
    # python3 tools/createCompletionLists.py
    PATH="$(pwd)/bin:${PATH}" mvn --errors package -DskipTests &&
    python3 -c 'from tools.createBinaryArchives import createBinaryArchive as main; main("linux", "x64")' &&
    rm -r ./bin
}

function install() {
  return 0
  # local pkg

  # pkg="${PROGRAM}-$(version::parse "${VERSION_TAG}")"
  # sudo unroll target/"${pkg}.tar.gz" $PREFIX/share &&
  #   link::update ${PREFIX}/share/"${pkg}"/bin/"${PROGRAM}" /usr/local/bin/${PROGRAM} &&
  #   link::update ${PREFIX}/share/"${pkg}"/bin/ltex-cli-plus /usr/local/bin/ltex-cli-plus
}

function clean() {
  return 0
}

function finish() { return 0; }

function uninstall() {
  local pkg

  pkg="${PROGRAM}-$(version::parse "${VERSION_TAG}")"
  sudo rm -r $PREFIX/share/"${pkg}" &&
    rm /usr/local/bin/${PROGRAM} &&
    rm /usr/local/bin/ltex-cli-plus
}

# source ./bobs/__tarball_github_install__.sh

# TARGET_SUFFIX='tar.gz'
# RELEASE_PATTERN='linux-x64'
# RELEASE_EXCLUDE_PATTERN=''

# function archive_release_target_name() {
#   echo "${PROGRAM}-$(version::parse "$VERSION_TAG")"
# }

# function install() {
#   (
#     cd "$(archive_release_target_name)" &&
#       link::update "$(pwd)"/bin/"${PROGRAM}" /usr/local/bin/${PROGRAM} &&
#       link::update "$(pwd)"/bin/ltex-cli-plus /usr/local/bin/ltex-cli-plus
#   )
# }

# function uninstall() {
#   rm -r "$(archive_release_target_name)" &&
#     sudo rm /usr/local/bin/${PROGRAM} &&
#     sudo rm /usr/local/bin/ltex-cli-plus
# }
