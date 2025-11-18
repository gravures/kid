# shellcheck disable=SC2034
REPO='https://github.com/BartSte/fzf-help.git'
PROGRAM='fzf-help'
DEST=$PREFIX

function list_versions {
  git::remote_ref "$REPO" tags
}

function get_latest_version() {
  local tag
  tag=$(git::remote_ref "$REPO" tags)
  echo "${tag#"refs/tags/"}"
}

function configure() { return 0; }

function build() { return 0; }

function install() {
  sudo mkdir -p "$DEST"/share/fzf-help
  sudo cp ./src/* "$DEST"/share/fzf-help

  if [[ ! -e "$DEST"/bin/fzf-help ]]; then
    sudo touch "$DEST"/bin/fzf-help
    sudo chmod +x "$DEST"/bin/fzf-help
    echo "#!/usr/bin/env bash" | sudo tee -a "$DEST"/bin/fzf-help
    echo "echo $VERSION_TAG" | sudo tee -a "$DEST"/bin/fzf-help
  fi
}

function clean() { return 0; }

function finish() { return 0; }

function uninstall() {
  sudo rm "$DEST"/bin/fzf-help
  sudo rm -rf "$DEST"/share/fzf-help
}
