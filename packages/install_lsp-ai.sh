# shellcheck disable=SC2034
REPO='https://github.com/SilasMarvin/lsp-ai.git'
PROGRAM='lsp-ai'

source ./dist/packages/__cargo_git_install__.sh
unset LOCKED

function get_version() {
  if [ -e "$HOME/.config/lsp-ai/version" ]; then
    cat "$HOME/.config/lsp-ai/version"
  else
    return 1
  fi
}

function install() {
  cargo install "$PROGRAM" --version "${VERSION_TAG#v*}" || return 1
}

function finish() {
  link::update "$HOME/.cargo/bin/$PROGRAM" "${PREFIX}/bin/$PROGRAM" || return 1
  mkdir -p "$HOME/.config/lsp-ai"
  echo "$(version::parse "$VERSION_TAG")" >"$HOME/.config/lsp-ai/version"
}

function uninstall() {
  cargo uninstall $PROGRAM
  sudo unlink "${PREFIX}/bin/$PROGRAM"
  rm "$HOME/.config/lsp-ai/version"
}
