# Functions related to distribution package management
#
# A this time only debian like distros are implemented but
# in future this could serve as an agnostic distribution interface.

##
# Test package installation
#
# Args:
#  (1) name of package to test
#
# Return:
#   0 if package is installed otherwise 1
pkg::installed() {
  local pkg=${1:? missing <name> parameter.}

  res=$(dpkg-query -f='${db:Status-Status}' -W "$pkg" 2>/dev/null)
  if [[ $res != installed ]]; then return 1; fi
}

##
# Filter out installed packages from an array
#
# example:
#   in=( apt vim git )
#   out=()
#   pkg::filter_installed in out
#   echo "${out[@]}"
#
# Args:
#   (1) array reference of input package name to test
#   (2) array reference to store non installed packages
pkg::filter_installed() {
  local -n input=${1:? missing <input> parameter}
  local -n output=${2:? missing <output> parameter}

  for pkg in "${input[@]}"; do
    if ! pkg::installed "$pkg"; then
      output+=("$pkg")
    fi
  done
}

##
# Install an array of package
#
# Args:
#   (1) array reference of input packages to install
pkg::install() {
  local -n pkg_list=${1:? missing <pkg_array> parameter}

  # shellcheck disable=SC2046
  sudo aptitude -s install "${pkg_list[@]}"
}

##
# prompt user confirmation to install missing packages from an array
#
# Args:
#   (1) array reference of input packages to install
pkg::install_missing() {
  declare -n pkg_list=${1:? missing parameter <pkg_list>}
  local missing=()

  # echo debug: "${pkg_list[@]}"

  pkg::filter_installed pkg_list missing

  if [[ ${#missing[@]} -gt 0 ]]; then
    say "the following package(s) need to be installed on your system <${missing[*]}>"
    read -rp "proceed with installation? [Y/n]: " confirm
    if [[ $confirm = [nN] ]]; then return 1; fi
    pkg::install missing
  fi
}
