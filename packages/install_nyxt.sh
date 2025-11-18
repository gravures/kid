#!/bin/bash
# shellcheck disable=SC2034
REPO='https://github.com/atlas-engineer/nyxt.git'
PROGRAM=nyxt
BUILD_DEPS=(libfixposix-dev)
RUNTIME_DEPS=(zstd enchant-2 glib-networking gobject-introspection libfixposix3 libwebkit2gtk-4.1-0 gstreamer1.0-gtk3 gstreamer1.0-plugins-base gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-plugins-good)

function configure() {
  git submodule update --init --recursive
}

function build() {
  make
}

function install() {
  sudo make install &&
    link::update /lib/x86_64-linux-gnu/libfixposix.so.3 /usr/local/lib/libfixposix.so
}

function clean() {
  make clean
}

function finish() {
  return 0
}

function uninstall() {
  sudo make uninstall
}
