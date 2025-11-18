#!/usr/bin/env bash
# shellcheck shell=bash

SCRIPT_NAME=kid
DEPENDENCIES=(stow equivs)
PACSTALL_DEPENDENCIES=(curl iputils-ping wget ca-certificates)

##
# Environment variables
KID_HOME_DIR=${KID_HOME_DIR:-"$HOME/mykid"}
BOB_REPOS_DIR=${BOB_REPOS_DIR:-"$HOME/.bob/repos"}

# imports
source ./libs/bashlib/bashlib.sh
source ./libs/bashlib/bashlib/file.sh
source ./libs/bashlib/bashlib/string.sh
source ./libs/bashlib/bashlib/scm.sh
source ./libs/bashlib/bashlib/array.sh

source ./libs/commons.sh
source ./libs/pkg.sh
source ./libs/parse_yaml.sh

##
# Yaml functions
function yaml_value() {
  local namespace=${1:? missing parameter <namespace>}
  local attr=${2:? missing parameter <attr>}
  local name="${namespace}_${attr}"
  echo "${!name}"
}

function yaml_list() {
  local namespace=${1:? missing parameter <namespace>}
  local attr=${2:? missing parameter <attr>}
  declare -n _out=${3:? missing parameter <out>}

  local list="${namespace}_${attr}_"
  list=${!list}
  _out=()
  for name in ${list}; do
    _out+=("${!name}")
  done
}

##
#
function init_home() {
  if [[ -e "${KID_HOME_DIR}" ]]; then
    _error "file path <${KID_HOME_DIR}> already exist."
    return 1
  fi

}

##
#
function ensure_home() {
  mkdir -p "${KID_HOME_DIR}/stows"
  mkdir -p "${KID_HOME_DIR}/packages"
  mkdir -p "${KID_HOME_DIR}/tasks"
  mkdir -p "${BOB_REPOS_DIR}"
}

#
function check_user_dist() {
  local dist=${KID_HOME_DIR}/dist.yaml

  if [[ ! -f ${dist} ]]; then
    _error "couldn't found dist file <$dist>"
    exit 1
  fi
  echo "${dist}"
}

#
function check_dependencies() {
  if ! pkg::install_missing DEPENDENCIES; then
    _error "can't continue without requirements installed, exiting..."
    exit 1
  fi
}

function check_bob_pkg() {
  local prog=${1:? missing parameter <prog>}
  local pkg=${2:-$prog}

  if ! command -v "$prog" &>/dev/null; then
    say "<$pkg> package will be build and installed on your system"
    read -rp "proceed with installation? [Y/n]: " confirm
    if [[ $confirm = [nN] ]]; then return 1; fi
    return "$(./bob install "$pkg")"
  fi
}

#
function check_packagers() {
  declare -n _packagers=${1:? missing parameters <packagers>}
  _packagers=()

  local _flatpak_sources=()
  local _apt_toolchain=()

  eval "$(parse_yaml "./default/dist.yaml")"
  eval "$(parse_yaml "$(check_user_dist)")"

  # flatpak state & sources
  if [[ $packagers_flatpak_enabled = yes ]]; then
    dep=(flatpak)
    if pkg::install_missing dep; then
      for src in $packagers_flatpak_sources_; do
        flatpak remote-add --if-not-exists "$(yaml_value "$src" 'options')" \
          "$(yaml_value "$src" 'name')" "$(yaml_value "$src" 'url')"
      done
      _packagers+=(flatpak)
    fi
  fi

  # bob state & dependencies
  if [[ $packagers_bob_enabled = yes ]]; then
    yaml_list 'toolchain' 'apt' _apt_toolchain
    if pkg::install_missing _apt_toolchain; then
      _packagers+=(bob)
    else
      return 0
    fi
  else
    return 0
  fi

  # uv state
  if [[ $packagers_uv_enabled = yes ]]; then
    if check_bob_pkg uv; then
      _packagers+=(uv)
    fi
  fi

  # npm state
  if [[ $packagers_npm_enabled = yes ]]; then
    if check_bob_pkg npm nvm; then
      _packagers+=(npm)
    fi
  fi
}

#
function sanity_check() {
  if ! command -v apt &>/dev/null; then
    say "apt command could not be found, exiting..."
    exit 1
  fi

  if ! command -v sudo &>/dev/null; then
    say "apt command could not be found, exitng..."
    exit 1
  fi

  check_dependencies
  ensure_home
}

##
# test_yaml
function test_yaml() {
  eval "$(parse_yaml "$(check_user_dist)")"

  for step in ${steps_}; do
    echo ${step#steps_*}:

    declare -a tasks apt flatpak uv bob npm

    doc=$(yaml_value ${step} 'doc')
    yaml_list ${step} 'tasks' tasks
    yaml_list ${step} 'apt' apt
    yaml_list ${step} 'flatpak' flatpak
    yaml_list ${step} 'uv' uv
    yaml_list ${step} 'bob' bob
    yaml_list ${step} 'npm' npm

    echo "  $doc"
    echo
    echo "  tasks: ${tasks[*]}"
    echo "  apt: ${apt[*]}"
    echo "  bob: ${bob[*]}"
    echo "  flatpak: ${flatpak[*]}"
    echo "  uv: ${uv[*]}"
    echo "  npm: ${npm[*]}"
    echo "  _________________________________"
    echo
  done
}

##
# install stow packages from a stow directory
#
# args:
#   {1}: a path to a stow directory where to look for stow packages
#   {2}: a list of stow package name to install
function stow_packages() {
  local directory=${1:? missing <directory> parameter.}
  local packages=(${@:2})
  local _folder _target _dir_name

  if [[ ! -d "${directory}" ]]; then
    _error "couldn't found <${directory}> stow directory."
    return 1
  fi

  _error "entering <${directory}> stow directory"
  _dir_name="$(basename "${directory}")"
  if [[ ! -f ${directory}/.stowrc ]]; then
    _error "couldn't found <.stowrc> file in directory <${directory}>"
    return 1
  else
    while IFS='=' read -r key val; do
      if [[ ${key} == "--target" ]]; then
        _target=${val}
        break
      fi
    done <"${directory}"/.stowrc
    if [[ -z ${_target} ]]; then
      _error "--target is not defined in .stowrc directory <${_dir_name}>"
      return 1
    fi
    _target=$(str::expand_home "${_target}")
  fi

  for _pkg in "${packages[@]}"; do
    _folder=${directory}/${_pkg}

    if [[ ! -d "${_folder}" ]]; then
      _error "couldn't found <${_pkg}> stow package."
      return 1
    fi

    readarray -t brokens < <(link::find_broken "${_target}" 3)
    for broken in "${brokens[@]}"; do
      read -rp "removing broken link <$broken>? [y/N]: " confirm
      if [[ $confirm == [yY] ]]; then
        sudo rm "${broken}"
      fi
    done

    _error "stowing package <${_pkg}> into target <${_target}>..."
    if [[ ! -w ${_target} ]]; then
      (
        cd "${directory}" || exit 1
        sudo stow "${_pkg}" --target="${_target}"
      )
    else
      (
        cd "${directory}" || exit 1
        stow -D "${_pkg}"
        stow --dir="${directory}" "${_pkg}"
      )
    fi
  done
}

##
# adopt a file or directory as part of a stow package
#
# args:
#   {1}: a path to a file or directory to be adopted as a stow package
#   {2}: a path to an existing stow package
function stow_adopt() {
  local what=${1}
  local package=${2}
  local repo directory package

  if [ -z "${2}" ]; then exit 1; fi

  repo=${KID_HOME_DIR}/stows
  directory=${repo}/$(dirname "${2}")
  package=${repo}/${2}

  if [ -d "$package" ] && [ -f "$directory/.stowrc" ]; then
    if [ -e "${what}" ]; then
      target="$(<"${directory}"/.stowrc)"
      target="$(str::expand_home "${target##*=}")"
      what="$(str::expand_home "$what")"

      if file::relative_to "${what}" "${target}"; then
        subdir=${what#"$target"}
        subdir=${subdir%/*}

        say "will moves <$what> to stow's package <$package/$subdir>"
        say "will creates subdir <$subdir> in <$package>"
        read -rp "please, confirm action? [y/N]: " confirm

        if [[ $confirm != [yY] ]]; then exit 0; fi

        # From here, do the real stuff
        mkdir -p "${package}/${subdir}"
        mv "$what" "${package}/${subdir}"
        echo

        if stow -v0 --restow --dir="$directory" --target="$target" "${package##*/}"; then
          say "<$what> successful stowed :)"
        else
          say "something goes wrong, restoring..."
          mv "${package}/${subdir}/${what##*/}" "${what%/*}"
          exit 1
        fi
      else
        say "<$what> is not contained by <$target>, aborting..."
        exit 1
      fi
    else
      say "$what not found"
      exit 1
    fi
  else
    say "$package is not a valid stow package"
    exit
  fi
}

function usage() {
  echo "$SCRIPT_NAME, easy debian customization"
  echo "   $SCRIPT_NAME home directory: $KID_HOME_DIR"
  echo
  echo "usage: $SCRIPT_NAME <command>"
  echo
  echo "valid commands are:"
  echo "   stows <stow_dir> <pkg> [...]:"
  echo "           install/update packages from a stow directory."
  echo "           ex: kid stow dotconfig all other             "
  echo
  echo "   adopt <src> <stow_dir/pkg>:"
  echo "           make a given config file/directory to be adopted"
  echo "           by the given stow package."
  echo "           ex: kid adopt ~/.config/myprogram dotconfig/all"
  echo
  echo "   bashlib : install the bashlib library system wide"
}

function main() {
  local command=${1:? missing <command> argument}
  local repo

  case $command in
  stow)
    sanity_check
    repo=${KID_HOME_DIR}/stows
    stow_packages "$repo/${2}" "${@:3}"
    ;;
  adopt)
    sanity_check
    stow_adopt "${2}" "${3}"
    exit 0
    ;;
  bashlib)
    sanity_check
    repo=$(scriptdir)
    stow_packages "$repo/libs" bashlib
    exit 0
    ;;
  test)
    packagers=()
    check_packagers packagers
    echo "${packagers[*]}"
    # test_yaml
    exit 0
    ;;
  *)
    usage
    ;;
  esac
}

##
# MAIN ENTRY POINT
if [ -z "${1}" ]; then
  usage
  exit 1
fi

main "${@}"
