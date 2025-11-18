# shellcheck disable=SC2034
REPO='https://github.com/huacnlee/color-lsp.git'
PROGRAM=color-lsp

function configure() {
  rustup override set stable
  rustup update stable
}

function build() {
  (
    cd color-lsp || return 1 &&
      cargo build --release --locked
  )
}

function install() {
  sudo cp target/release/${PROGRAM} ${PREFIX}/bin
}

function clean() {
  cargo clean
}

function finish() {
  return 0
}

function uninstall() {
  sudo rm ${PREFIX}/bin/${PROGRAM}
}
