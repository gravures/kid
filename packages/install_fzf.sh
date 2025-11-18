# shellcheck disable=SC2034
REPO='https://github.com/junegunn/fzf.git'
PROGRAM=fzf

function clone() { return 0; }

function checkout() {
  local target_url

  target_url=$(find_github_release_target linux_amd64)
  checkout_release_target "$target_url" clean
}

function configure() { return 0; }

function build() { return 0; }

function install() {
  sudo cp -r "$PROGRAM" "$PREFIX"/bin
}

function clean() { return 0; }

function finish() { return 0; }

function uninstall() {
  sudo rm -r "$PREFIX"/bin/"$PROGRAM"
}
