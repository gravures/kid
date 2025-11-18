# shellcheck disable=SC2034
REPO=https://github.com/abetlen/llama-cpp-python.git
PROGRAM=llamacpp-server
BOB_DEPS=(uv)
BUILD_DEPS=(libvulkan-dev libopenblas-dev libopenblas64-dev)
RUNTIME_DEPS=(libopenblas0 libopenblas64-0 glslc)

UV_DIR=$(uv tool dir)/llama-cpp-python
LLAMACPP_HOME=${PREFIX}/share/llamacpp

function list_versions {
  while IFS= read -r line; do
    line=${line#"refs/tags/"}
    # filter out version tag like v0.2.30-metal
    if [[ $line =~ ^v[0-9]+\.[0-9]+.[0-9]+$ ]]; then
      echo "$line"
    fi
  done < <(git::remote_ref $REPO tags)
}

function clone() {
  local repo=$1
  local directory=$2
  git clone --recurse-submodules "$repo" "$directory"
}

function configure() {
  # Add a custom script to launch llamacpp-python server
  git restore pyproject.toml
  sed -i ' $a \\n[project.scripts]' pyproject.toml &&
    sed -i '$a llamacpp-server = "llama_cpp.server.__main__:main"' pyproject.toml

  # Add llamacpp system user and group (needed before install stage)
  say "adding llamacpp system user and group..."
  sudo adduser --system --group --shell /bin/false --home "${LLAMACPP_HOME}" llamacpp &&
    sudo adduser "${USER}" llamacpp

  # add llamacpp to render group allowing access to gpu
  sudo adduser llamacpp render
}

function build() {
  # make a self contained virtual env linked to system python interpreter
  uv venv --link-mode copy --no-managed-python \
    --no-python-downloads # --relocatable

  # install huggingface cli program for model download feature inside venv
  uv pip install --compile-bytecode --link-mode copy "huggingface_hub[cli]"

  # build llamacpp with vulkan support installing it in venv
  CMAKE_ARGS="-DGGML_BLAS=ON -DGGML_BLAS_VENDOR=OpenBLAS -DGGML_VULKAN=1" \
    uv sync --inexact --compile-bytecode --no-editable \
    --link-mode copy --verbose --extra 'server'

  # relocate shebang of python launchers filtering out unneeded ones
  local esc
  esc=${LLAMACPP_HOME//\//\\\/}

  for file in .venv/bin/*; do
    name=$(basename "$file")
    case $name in
    llamacpp-server | huggingface-cli | tiny-agents)
      sed -i "1 s/^.*\$/\#\!$esc\/bin\/python3/" "$file"
      ;;
    python*)
      continue
      ;;
    *)
      rm "$file"
      ;;
    esac
  done
}

function install() {
  # install all venv contents in PREFIX/share/llamacpp
  # which is the home of llamacpp user
  sudo cp -r --preserve=mode,timestamp -t "${LLAMACPP_HOME}" .venv/*
  sudo chown -R llamacpp:llamacpp "${LLAMACPP_HOME}"
}

function clean() {
  # make clean
  # rm -rf .venv
  return 0
}

function finish() {
  # pretty launchers
  sudo touch "${PREFIX}/bin/huggingface"
  echo '#!/usr/bin/env bash' | sudo tee -a ${PREFIX}/bin/huggingface
  echo "HF_HOME=${LLAMACPP_HOME}/huggingface ${LLAMACPP_HOME}/bin/huggingface-cli \$@" | sudo tee -a ${PREFIX}/bin/huggingface
  sudo chmod +x ${PREFIX}/bin/huggingface
  sudo ln -s "${LLAMACPP_HOME}/bin/llamacpp-server" "${PREFIX}/bin/llamacpp-server"

  # create llamacpp-server config if not present
  if [[ ! -e ${LLAMACPP_HOME}/config.json ]]; then
    say "creating llamacpp server config file <$LLAMACPP_HOME/config.json> ..."
    cat <<EOF | sudo tee "${LLAMACPP_HOME}/config.json"
{
    "host": "localhost",
    "port": 9999,
    "models": [
    ]
}
EOF
  fi
  sudo chmod 664 "${LLAMACPP_HOME}/config.json"

  # create huggingface cache repo where models will be downloaded
  sudo mkdir --parent "${LLAMACPP_HOME}/huggingface"
  sudo chown llamacpp:llamacpp "${LLAMACPP_HOME}/huggingface"
  sudo chmod 775 "${LLAMACPP_HOME}/huggingface"
  sudo chmod g+s "${LLAMACPP_HOME}/huggingface"
  sudo setfacl -R -m g::rwx "${LLAMACPP_HOME}/huggingface"
  sudo setfacl -R -m o::rx "${LLAMACPP_HOME}/huggingface"
  
  # create service
  # see: https://www.baeldung.com/linux/ulimit-limits-systemd-units
  say "creating systemd llamacpp service..."
  cat <<EOF | sudo tee /etc/systemd/system/llamacpp.service
[Unit]
Description=Llamacpp service
After=network-online.target

[Service]
type=exec
ExecStart=${LLAMACPP_HOME}/bin/llamacpp-server --config_file ${LLAMACPP_HOME}/config.json
User=llamacpp
Group=llamacpp
Restart=always
RestartSec=3
MemoryHigh=50%
MemoryMax=75%
LimitMEMLOCK=600M
Environment="PATH=${LLAMACPP_HOME}/bin:\$PATH"
Environment="HF_HOME=${LLAMACPP_HOME}/huggingface"

[Install]
WantedBy=default.target
EOF

  sudo systemctl daemon-reload
  sudo systemctl enable llamacpp
  sudo systemctl start llamacpp

  say "llamacpp service enabled..."
}

function uninstall() {
  sudo systemctl stop llamacpp
  sudo systemctl disable llamacpp
  sudo rm /etc/systemd/system/llamacpp.service

  sudo rm "${PREFIX}/bin/huggingface"
  sudo rm "${PREFIX}/bin/llamacpp-server"

  say "do yo want to suppress llamacpp system user,"
  read -rp "becarefull this will delete all huggingface downloaded models ? (Y/N): " confirm
  if [[ $confirm == [yY] ]]; then
    say "making a server config backup in <$USER/.config/llamacpp>"
    mkdir --parents "$USER/.config/llamacpp"
    cp -i "$LLAMACPP_HOME/config.json" "$USER/.config/llamacpp/config.json.bak"
    say "suppressing llamacpp user, wipping out all its data..."
    sudo deluser --group --remove-home llamacpp
  else
    say "removing only llamacpp binaries and librayries..."
    sudo rm -rf "${LLAMACPP_HOME}/bin"
    sudo rm -rf "${LLAMACPP_HOME}/lib"
    sudo rm -rf "${LLAMACPP_HOME}/lib64"
    sudo rm -rf "${LLAMACPP_HOME}/pyvenv.cfg"
  fi
}
