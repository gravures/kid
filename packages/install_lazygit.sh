# shellcheck disable=SC2034
REPO='https://github.com/jesseduffield/lazygit.git'
PROGRAM=lazygit

function get_version() {
  local program=$1
  version::parse "$($program -v | cut -d, -f4)"
  return $?
}

function clone() { return 0; }

function checkout() {
  local target_url

  target_url=$(find_github_release_target Linux_x86_64)
  checkout_release_target "$target_url" clean
}

function configure() { return 0; }

function build() { return 0; }

function install() {
  sudo cp -r $PROGRAM /usr/local/bin
}

function clean() { return 0; }

function finish() { return 0; }

function uninstall() {
  sudo rm -r /usr/local/bin/"$PROGRAM"
}
