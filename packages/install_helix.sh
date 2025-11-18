# shellcheck disable=SC2034
REPO='https://github.com/helix-editor/helix'
PROGRAM=hx

function configure() {
  rustup override set stable
  rustup update stable
}

function build() {
  return 0
}

function install() {
  cargo install --path helix-term --locked || return 1

  rm -r -f "$HOME/.config/helix/runtime" || return 1
  cp -r runtime "$HOME/.config/helix/" || return 1
}

function clean() {
  cargo clean
}

function finish() {
  link::update "$HOME/.cargo/bin/$PROGRAM" /usr/local/bin/"$PROGRAM" || return 1
  hx --health
}

function uninstall() {
  cargo uninstall helix-term
  sudo unlink /usr/local/bin/$PROGRAM
}
