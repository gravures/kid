# NOTE: This script not handle installations of GPU needed component.
# shellcheck disable=SC2034
source ./dist/packages/__tarball_github_install__.sh

REPO=https://github.com/ollama/ollama.git
PROGRAM=ollama
BUILD_DEPS=()
RUNTIME_DEPS=()
TARGET_SUFFIX=tgz
RELEASE_PATTERN=linux-amd64
RELEASE_EXCLUDE_PATTERN=rocm
DEST="$PREFIX"/ollama

function archive_release_target_name() {
  #  ollama-linux-amd64
  echo "${PROGRAM}-${RELEASE_PATTERN}"
}

function install() {
  sudo cp -r --preserve=mode,timestamp ./ -t ${PREFIX}
}

function finish() {
  # Add ollama user and group
  say "adding ollama system user and group..."
  sudo adduser --system --group --shell /bin/false --home ${PREFIX}/share/ollama ollama &&
    sudo adduser ${USER} ollama

  #
  # For doc on environment variales,
  # see: https://github.com/ollama/ollama/blob/main/docs/faq.md
  say "creating systemd ollama service..."
  cat <<EOF | sudo tee /etc/systemd/system/ollama.service
[Unit]
Description=Ollama service
After=network-online.target

[Service]
ExecStart=${PREFIX}/bin/ollama serve
User=ollama
Group=ollama
Restart=always
RestartSec=3
Environment="PATH=\$PATH"
Environment="OLLAMA_HOST=127.0.0.1:11434"
Environment="OLLAMA_MODELS=${PREFIX}/share/ollama/models"
Environment="OLLAMA_KEEP_ALIVE=15m"
Environment="OLLAMA_MAX_LOADED_MODELS=2"
Environment="OLLAMA_NUM_PARALLEL=1"
Environment="OLLAMA_FLASH_ATTENTION=1"
Environment="OLLAMA_KV_CACHE_TYPE=q8_0"

[Install]
WantedBy=default.target
EOF

  sudo systemctl daemon-reload
  sudo systemctl enable ollama
  sudo systemctl start ollama

  say "ollama service enabled..."
  say "you should need to logout of your session to run ollama without privilege."
}

function clean() {
  rm -rf ./bin
  rm -rf ./lib
}

function uninstall() {
  sudo systemctl stop ollama
  sudo systemctl disable ollama
  sudo rm /etc/systemd/system/ollama.service
  sudo rm ${PREFIX}/bin/${PROGRAM}
  sudo rm -rf ${PREFIX}/lib/${PROGRAM}

  read -rp "do yo want to suppress all ollama data (ollama user, downloaded models, etc...) ? (Y/N): " confirm
  if [[ $confirm == [yY] ]]; then
    sudo deluser --group --remove-home ollama
  fi
}
