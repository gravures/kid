#! ...
# shellcheck source-path=SCRIPTDIR
# shellcheck shell=bash

#
# NOTE: All codes here should preferably depends only on bash shell builtin
#       commands and features. External programs when used, should be ones
#       available on most linux system base installation.
#
# see:
#  https://google.github.io/styleguide/shellguide.html#s4.2-function-comments
#

#####################################################################
#  BASE FUNCTIONS
#####################################################################
function _error() {
  echo "$*" >&2
}

# Get the directory where the calling script reside.
#
# see: https://stackoverflow.com/questions/59895/how-do-i-get-the-directory-
#      where-a-bash-\script-is-located-from-within-the-script
#
# Outputs:
#   the directory's absolute path
function scriptdir() {
  local dir
  local source

  source="${BASH_SOURCE[1]}"

  while [ -L "$source" ]; do
    dir=$(cd -P "$(dirname "$source")" >/dev/null 2>&1 && pwd)
    source=$(readlink "$source")
    [[ $source != /* ]] && source=$dir/$source
  done
  (cd -P "$(dirname "$source")" >/dev/null 2>&1 && pwd)
}

#####################################################################
#  IMPORTED FUNCTIONS
#####################################################################
#! ,,,
# shellcheck source-path=SCRIPTDIR
HERE="$(scriptdir)"
source "${HERE}/bashlib/shell.sh"
source "${HERE}/bashlib/string.sh"
source "${HERE}/bashlib/array.sh"
source "${HERE}/bashlib/scm.sh"
source "${HERE}/bashlib/file.sh"
