# shellcheck disable=SC2034
REPO='https://github.com/ValveSoftware/gamescope.git'
PROGRAM=gamescope
BUILD_DEPS=(libeis-dev libluajit-5.1-dev libpipewire-0.3-dev libxkbcommon-x11-dev libxkbcommon-dev libcap2-dev libsdl2-dev libpixman-1-dev libinput-dev libseat-dev libxcb-composite0-dev libxcb-icccm4-dev libxcb-res0-dev libliftoff-dev libbenchmark-dev hwdata libbenchmark1.9.1 libx11-xcb-dev libxdamage-dev libxcomposite-dev libxtst-dev libxres-dev libxmu-dev libwlroots-0.18-dev libstb-dev libavif-dev glslang-dev libxcb-errors-dev)
RUNTIME_DEPS=(luajit libwlroots10 wayland-protocols libstb0 glslang-tools libxcb-errors0)
DEST="$PREFIX"/gamescope

function list_versions {
  git::remote_ref "$REPO" tags
}

function get_latest_version() {
  local tag
  tag=$(git::remote_ref "$REPO" tags 0)
  tag="${tag#"refs/tags/"}"
  echo "${tag%^\{\}}"

  # version::parse "$(git::remote_ref . tags 1)"

  # 3.16.11: Windows scRGB is not supported on GNOME, Hyprland #1825

  # echo 3.14.2  # last version that dont look for /usr/share/wayland-potocols/stable/linux-dmabuf-unstable-v1.xml

  # echo 3.13.8 # last version for wayland-server 1.21.0  # FTB

  # 3.12.5 is the last version that works without this bug:
  # vulkan: vkCreateDevice failed (VkResult: -7)
  # https://github.com/ValveSoftware/gamescope/issues/991
  # patch: https://github.com/ValveSoftware/gamescope/commit/e072e39d4938cc923642a462ae7338352e3f3325
  # echo 3.15.17
}

function checkout() {
  local tag=$1
  git fetch --tags --quiet &&
    git checkout "$tag" &&
    git submodule update --init
  return 0
}

function configure() {
  meson setup build &&
    meson configure --prefix="$DEST" build
}

function build() {
  ninja -C build
}

function install() {
  sudo meson install -C build/ --skip-subprojects
}

function finish() {
  touch "$HOME"/.local/bin/gamescope
  echo "#!/usr/bin/env bash" >"$HOME"/.local/bin/gamescope
  echo "LD_LIBRARY_PATH=${DEST}/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH} \\" >>"$HOME"/.local/bin/gamescope
  echo "XDG_DATA_DIRS=${DEST}/share:${XDG_DATA_DIRS} \\" >>"$HOME"/.local/bin/gamescope
  echo "PATH=${DEST}/bin:${PATH} \\" >>"$HOME"/.local/bin/gamescope
  echo "$DEST"'/bin/gamescope "$@"' >>"$HOME"/.local/bin/gamescope
  chmod +x "$HOME"/.local/bin/gamescope
}

function clean() {
  rm -rf build
}

function uninstall() {
  sudo rm -rf $DEST/
  rm "$HOME"/.local/bin/gamescope
}
