# shellcheck disable=SC2034
REPO=https://github.com/cocogitto/cocogitto.git
PROGRAM=cog

source ./dist/packages/__cargo_git_install__.sh
unset LOCKED

function install() {
  cargo install --git "$REPO" --tag "${VERSION_TAG}" cocogitto ${LOCKED}
}

function uninstall() {
  cargo uninstall cocogitto
  sudo unlink "$PREFIX"/bin/"$PROGRAM"
}
