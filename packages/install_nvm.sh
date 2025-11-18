# shellcheck disable=SC2034
REPO='https://github.com/nvm-sh/nvm.git'
PROGRAM=nvm

function get_version() {
  if [[ ! -d $HOME/.nvm ]]; then
    return 1
  fi
  version=$(cat $HOME/.nvm/package.json | grep \"version\":)
  echo $(version::parse ${version##*\"version\":})
}

function configure() { return 0; }

function clone() {
  local repo=$1
  local directory=$2

  rm -r "$directory"
  git clone "$repo" "$directory"
  link::update "$HOME/.nvm" "$directory"
}

function reset() { return 0; }

function build() { return 0; }

function install() { return 0; }

function clean() {
  # export NVM_DIR="$HOME/.nvm"
  # [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # This loads nvm
  return 0
}

function finish() { return 0; }

function uninstall() {
  nvm unload
  rm "$HOME/.nvm"
  cd ..
  rm -rf "$PROGRAM"
}
