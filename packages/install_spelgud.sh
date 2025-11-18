# shellcheck disable=SC2034
REPO=https://github.com/rcorre/spelgud
PROGRAM=spelgud

source ./dist/packages/__cargo_git_install__.sh
unset LOCKED

function list_versions {
  git::remote_ref "$REPO" tags
}

function get_latest_version() {
  # no version tag at all
  git ls-remote --sort version:refname $REPO | grep HEAD | cut -f1
}

function install() {
  cargo install --git "$REPO" "$PROGRAM" || return 1
}

function finish() {
  link::update "$HOME/.cargo/bin/$PROGRAM" "/usr/local/bin/$PROGRAM"
}
