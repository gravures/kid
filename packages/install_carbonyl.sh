# shellcheck disable=SC2034
REPO='https://github.com/fathyb/carbonyl.git'
PROGRAM=carbonyl

function checkout() {
  local target_url

  target_url=$(find_github_release_target linux-amd64)
  checkout_release_target "$target_url" clean
}

function clone() { return 0; }

function configure() { return 0; }

function build() { return 0; }

function install() {
  local unrolled

  unrolled="$PROGRAM"-"$(version::parse "$VERSION_TAG")"
  sudo cp -r "$unrolled" /usr/local/share
  link::update /usr/local/share/"$unrolled"/$PROGRAM /usr/local/bin/"$PROGRAM"
}

function clean() { return 0; }

function finish() { return 0; }

function uninstall() {
  local package

  package="$PROGRAM"-"$(version::parse "$(get_version $PROGRAM)")"
  sudo rm -r /usr/local/share/"$package"
  sudo unlink /usr/local/bin/"$PROGRAM"
}
