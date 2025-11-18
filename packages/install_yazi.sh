# shellcheck disable=SC2034
REPO='https://github.com/sxyazi/yazi.git'
PROGRAM='ya'
RUNTIME_DEPS=(ffmpegthumbnailer ffmpeg 7zip unar jq poppler-utils wl-clipboard xclip fd-find ripgrep imagemagick)

source ./dist/packages/__cargo_git_install__.sh

function install() {
  cargo install --git "$REPO" --tag "$VERSION_TAG" yazi-fm yazi-cli $LOCKED || return 1
}

function finish() {
  link::update "$HOME/.cargo/bin/$PROGRAM" "/usr/local/bin/$PROGRAM" || return 1
  link::update "$HOME/.cargo/bin/yazi" "/usr/local/bin/yazi" || return 1
}

function uninstall() {
  cargo uninstall yazi-fm yazi-cli
  sudo unlink /usr/local/bin/ya
  sudo unlink /usr/local/bin/yazi
}
