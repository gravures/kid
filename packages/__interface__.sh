function not_implemented() {
  echo "Not implemented"
  exit 1
}

######################################################
# INSTALLER INTERFACE: installer should implement all
# 'not_implemented' functions and 'undefined' variables.
# installer could also provide alternative implementations
# for other functions.

REPO=undefined
NAME=undefined
PROGRAM=undefined
TOOLCHAIN=undefined
BOB_DEPS=()
BUILD_DEPS=()
RUNTIME_DEPS=()
PREFIX=/usr/local

# Outputs the installed version of a package.
#
# By default try to return the output of program --version.
# So it could be needed for installers to overwrite
# this function when this cannot work (eg: a library).
#
# Output:
#    A version string that could include
#    the program name.
#
# Returns:
#    error code 1 if cannot be determined
function get_version() {
  local program=$1
  program::version "$program"
  return $?
}

# Outputs knowns available versions.
#
# Output will be a list git tags for the current
# project repository.
#
# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function list_versions {
  github::releases "$REPO"
}

# Outputs the latest version.
#
# Output will be a git tag for the current
# project repository.
#
# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
# function get_latest_version() {
#   github::releases "$REPO" 0
# }

# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite)..
function clone() {
  local repo=$1
  local directory=$2
  git clone "$repo" "$directory"
}

# Git reset the repository.
#
# reset is enforced to avoid
# any possible merging confusion.
#
# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function reset() {
  git reset --hard HEAD
  git clean -df
  git pull --rebase --prune
}

# Checkout the working tree.
#
# Checkout is done with the actual defined tag.
#
# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function checkout() {
  local tag=$1
  git fetch --tags --quiet &&
    git checkout "$tag"
}

# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function configure() {
  not_implemented
}

# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function build() {
  not_implemented
}

# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function install() {
  not_implemented
}

# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function clean() {
  not_implemented
}

# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function finish() {
  not_implemented
}

# This function is called at the root of the cloned
# repository directory (no need to <cd> inside
# an overwrite).
function uninstall() {
  not_implemented
}
