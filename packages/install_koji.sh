# shellcheck disable=SC2034
REPO='https://github.com/cococonscious/koji.git'
PROGRAM=koji
BUILD_DEPS=(libssl-dev)
RUNTIME_DEPS=(openssl)

source ./dist/packages/__cargo_git_install__.sh
