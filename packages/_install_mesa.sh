#!/usr/bin/env bash

# shellcheck disable=SC2034
REPO='https://gitlab.freedesktop.org/mesa/mesa.git'
PROGRAM=mesa
BUILD_DEPS=(
  linux-libc-dev libc6-dev libvdpau-dev libvulkan-dev libxv-dev libva-dev zlib1g-dev libzstd-dev libexpat1-dev libelf-dev libglvnd-dev libunwind-dev libwayland-dev libwayland-egl-backend-dev libx11-dev libxext-dev libxfixes-dev libxcb-glx0-dev libxcb-shm0-dev libxcb1-dev libx11-xcb-dev libxcb-dri2-0-dev libxcb-dri3-dev libxcb-present-dev libxcb-sync-dev libxcb-keysyms1-dev libxshmfence-dev x11proto-dev libxxf86vm-dev libxcb-xfixes0-dev libxcb-randr0-dev libxrandr-dev libxdamage-dev libxcb-sync-dev libsensors-dev libomxil-bellagio-dev
  # OPENCL: LLVM VERSION 15 > debian 12 Bookworm
  llvm-15-dev libclang-15-dev libclang-cpp15-dev libllvmspirvlib-15-dev libclc-15-dev
  # DIRECTX
  directx-headers-dev
  # LIBDRM
  libdrm-dev
  # BUILD TOOLS
  get-text quilt xsltproc bison flex glslang-tools llvm-15 libwayland-bin wayland-protocols
)
RUNTIME_DEPS=(mesa-utils vulkan-tools libllvm15 libllvmspirvlib15 )
DEST=/opt/mesa

function get_latest_version() {
    echo 23.2
}