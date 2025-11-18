#####################################################################
#  TEXT PROCESSING / FILTERINGS
#####################################################################

# Expand '~' and '$HOME' in a string
#
# Args:
#   (1) the string to expand
#
# Outputs:
#   the expanded string
function str::expand_home() {
  local v
  v=${1//\$HOME/$HOME}
  echo "${v//\~/$HOME}"
}

# Filters out a list of urls.
#
# Args:
#   (1) a string as a list of urls separated by a semi-colon
#   (2) a bash regex pattern for which the path part of the url
#       should match
#   (3) a bash regex pattern for which the path should not match
#
# Outputs:
#   a list of filtered urls separated by semi-colons
#
# Returns:
#   error code 1 if nothings remains after filtering
function str::filter_url() {
  local urls=$1
  local match=${2:-""}
  local exclude=${3}
  local sep=";"
  local path result

  while IFS= read -d "$sep" -r line; do
    path=${line##*/}
    if [[ $path =~ $match ]]; then
      if [[ -n $exclude ]] && [[ $path =~ $exclude ]]; then continue; fi
      result=${result}${line}"${sep}"
    fi
  done < <(printf "%s${sep}" "$urls")

  if [ -z "$result" ]; then return 1; else
    printf "%b" "${result%"$sep"}"
  fi
}

# Split a string into an array.
#
# local my_array
# str::split 'paris;zanzibar;moscow;alberta' my_array ';'
#
# Args:
# 	(1) the input string
#   (2) array reference to store words
#   (3) splitting character, default to space
#
# see:
# https://stackoverflow.com/questions/10586153/how-to-split-a-string-into-an-array-in-bash
function str::split() {
  local string=$1
  local -n __array=$2
  local sep=${3:-" "}

  readarray -td"$sep" __array <<<"$string$sep"
  unset '__array[-1]'
}

#####################################################################
#  VERSION STRINGS PROCESSING
#####################################################################

# Extract a version number from a string.
#
# see: https://packaging.python.org/en/latest/specifications/version-specifiers
#
# Args:
#   (1) Any string
#
# Outputs:
#   a version number if found, else nothing
#
# Returns:
#   error code 1 if nothings was found
function version::parse() {
  local semantic_versioning
  local input=$1

  # semantic_versioning='(?:(?:(?P<epoch>[0-9]+)!)?(?P<release>[0-9]+(?:\.[0-9]+)*)(?P<pre>[-_\.]?(?P<pre_l>(a(lpha)?|b(eta)?|c|rc|pre(view)?))[-_\.]?(?P<pre_n>[0-9]+)?)?(?P<post>(?:-(?P<post_n1>[0-9]+))|(?:[-_\.]?(?P<post_l>post|r(ev)?)[-_\.]?(?P<post_n2>[0-9]+)?))?(?P<dev>[-_\.]?(?P<dev_l>(dev(el)?))[-_\.]?(?P<dev_n>[0-9]+)?)?)(?:\+(?P<local>[a-z0-9]+(?:[-_\.][a-z0-9]+)*))?'

  semantic_versioning='(?:(?:(?P<epoch>[0-9]+)!)?(?P<release>[0-9]+(?:\.[0-9]+)*)(?P<pre>[-_\.]?(?P<pre_l>(a(lpha)?|b(eta)?|c|rc|pre(view)?))[-_\.]?(?P<pre_n>[0-9]+)?)?(?P<post>(?:-(?P<post_n1>[0-9]+))|(?:[-_\.]?(?P<post_l>post|r(ev)?)[-_\.]?(?P<post_n2>[0-9]+)?))?(?P<dev>[-_\.]?(?P<dev_l>(dev(el)?))[-_\.]?(?P<dev_n>[0-9]+)?)?(?P<local>[-_\.]?(?P<local_n>[a-z0-9]+)*))?'

  echo "$input" | grep -P -o -e "$semantic_versioning" | sed 1q
}

# Compare two versions string number.
#
# Returns:
#   code 0 if versions string are equal
#   code 1 if version 1 is greater than version 2
#   code 2 if version 2 is greater than version 2
#
# see: https://www.baeldung.com/linux/compare-dot-separated-version-string
version::compare() {
  if [[ $1 == "$2" ]]; then
    return 0
  fi

  local IFS=.

  #  Everything after the first character not in [^0-9.] is compared
  # shellcheck disable=SC2206
  local i a=(${1%%[^0-9.]*}) b=(${2%%[^0-9.]*})
  # shellcheck disable=SC2295
  local arem=${1#${1%%[^0-9.]*}} brem=${2#${2%%[^0-9.]*}}

  for ((i = 0; i < ${#a[@]} || i < ${#b[@]}; i++)); do
    if ((10#${a[i]:-0} < 10#${b[i]:-0})); then
      return 2
    elif ((10#${a[i]:-0} > 10#${b[i]:-0})); then
      return 1
    fi
  done

  # examine version suffixes only for numbering equality
  if [ -z "$arem" ] && [ -n "$brem" ]; then
    return 1
  elif [ -n "$arem" ] && [ -z "$brem" ]; then
    return 2
  elif [ "$arem" '<' "$brem" ]; then
    return 2
  elif [ "$arem" '>' "$brem" ]; then
    return 1
  fi

  return 0
}
