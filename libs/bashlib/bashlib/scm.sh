# shellcheck disable=SC2148
#####################################################################
#  GITHUB
#####################################################################

# Outputs a json string as a list of releases infos for a repo.
#
# Json formatted string will be output as returned by github api.
#
# This function cache the result coming from github api,
# this way there is no way to reach the maximum github
# api request per hour. This also make subsequent call
# faster. Cache will be valid for the current day.
#
# Args:
#   (1) a valid github repo URL
function github::releases_json() {
  local url=${1:? missing <url> parameter.}
  local account repo vendor ghapi cache result

  url=${url%".git"}
  account=$(dirname "$url")
  repo=${url##*/}
  vendor=${account##*/}
  ghapi="https://api.github.com/repos/$vendor/$repo/releases"
  cache="github_releases@${vendor}#${repo}:$(date +%y_%m_%_d).json"

  if [[ ! -f ~/tmp/"$cache" ]]; then curl -s "$ghapi" >~/tmp/"$cache"; fi

  cat ~/tmp/"${cache}"
}

# Outputs list of release tags for a github repo.
#
# Tags will be printed out one by line. Nothing will
# be printed if no release tag were found.
#
# If a second parameter as an integer is given,
# outputs the nth release tag, beginning at index 0.
#
# Args:
#   (1) a github repo URL to parse for release assets
#   (2) a number, 0 is the latest release tag
#
# Returns:
#   error code 1 if no release tag were found.
function github::releases() {
  local url=${1:? missing <url> parameter.}
  local nth=${2}
  local json result IFS i

  json=$(github::releases_json "$url")
  json=$(grep tag_name <<<"$json")
  nth=${nth:+"$((nth + 1))"}
  i=1

  while IFS= read -r line; do
    line=${line##*: \"}
    if [[ -n $nth ]]; then
      result=${line%\"*}
      ((i == nth)) && break || i=$((i + 1))
    else
      result=${result}${line%\"*}"\n"
    fi
  done < <(printf '%s\n' "$json")

  if [ -z "$result" ]; then return 1; else printf "%b" "$result"; fi
}

# Outputs asset's URLS for a release tag of a github repo.
#
# All urls will be printed on the same line separated
# by a semi-colon. Nothing will be printed if no urls were found.
#
# Args:
#   (1) a github repo URL to parse for release assets
#   (2) a version tag to look for
#
# Returns:
#   error code 1 if no urls were found.
function github::assets() {
  local url=${1:? missing <url> parameter.}
  local tag=${2:? missing <tag> parameter.}
  local rg_tag rg_asset rg_stop fit result
  local IFS

  rg_tag="^\s*\"tag_name\".*${tag}"
  rg_asset="^.*browser_download_url"
  rg_stop="^.*assets_url"
  while IFS= read -r line; do
    if [[ -v $fit ]]; then
      if [[ $line =~ $rg_stop ]]; then break; fi
      if [[ $line =~ $rg_asset ]]; then
        line=${line##*: \"}
        result="${result}${line:0:-1};"
      fi
    elif [[ $line =~ $rg_tag ]]; then
      fit=1
    fi
  done < <(printf '%s\n' "$(github::releases_json "$url")")
  if [ -z "$result" ]; then return 1; else printf "%s" "$result"; fi
}

# Outputs asset's URLS for the latest release of a github repo.
#
# All urls will be printed on the same line separated by a semi-colon.
# Nothing will be printed if no urls were found or if the maximum
# github api request per hour was reached.
#
# Args:
#   (1) a github repo URL to parse for release assets
#
# Returns:
#   error code 1 if no urls were found.
function github::last_assets() {
  local url=${1:? missing <url> parameter.}
  local account repo vendor ghapi result

  url=${url%".git"}
  account=$(dirname "$url")
  repo=${url##*/}
  vendor=${account##*/}
  ghapi="https://api.github.com/repos/$vendor/$repo/releases/latest"
  result=$(curl -s "$ghapi" | grep browser_download_url | cut -d\" -f4 | tr '\n' ';' | sed -e "s/;$//")
  if [ -z "$result" ]; then return 1; else printf "%s" "$result"; fi
}

#####################################################################
#  GIT
#####################################################################

# Test if a directory is a valid git repo.
#
# Args:
#   (1) a git repo directory to parse
#       default to current working directory
#
# Returns:
#   error code > 0 if not a git repo
function git::is_repo() {
  local cwd=${1:-"$(pwd)"}

  if [ ! -d "$cwd" ]; then return 1; fi
  (
    cd "$cwd" || return 1
    git status --porcelain 2>/dev/null
  )
  return "$?"
}

# Echo the last commit of a git repo
# without fetching anything.
#
# Args:
#   (1) a git repo directory to parse
#       default to current working directory
#   (2) branch name to parse, default to master
#
# Outputs:
#   the last commit hash
#
# Returns:
#   error code 1 if not in a git repo
function git::last_commit() {
  local cwd=${1:-"$(pwd)"}
  local branch=${2:-"master"}
  local hash code

  if ! git::is_repo "$cwd"; then return 1; fi

  hash=$(
    cd "$cwd" || return 1
    git ls-remote --heads origin 2>/dev/null | grep "$branch" | cut -f1
  )
  code="$?"
  echo "$hash"
  return "$code"
}

# Echo the latest release tag of a git repo.
#
# Args:
#   (1) a git repo directory to parse
#       default to current working directory
#
# Returns:
#   error code 1 if not in a git repo
#
# TODO: look closer to this one related to previous
function git::last_tag() {
  local cwd=${1:-"$(pwd)"}
  local tag code

  if ! git::is_repo "$cwd"; then return 1; fi

  tag=$(
    cd "$cwd" || return 1
    local hash
    git fetch --tags --all --quiet 2>/dev/null
    hash="$(git rev-list --tags --max-count=1)"
    git describe --tags "$hash"
  )
  code="$?"
  echo "$tag"
  return "$code"
}

# Outputs the git refs of a git repo
#
# By default, outputs a list of refs, for
# selecting a specific one, provide a number
# as third parameter.
#
# Args:
#   (0) a git repository as an url or a local directory: mandatory
#   (1) a pattern to filter reference, eg: releases.
#       default to '.'
#   (2) a number to select a specific ref in the list,
#       0 meaning the last ref.
# Returns:
#   error code 1 if no url was provided, or if there
#   is any result at all.
function git::remote_ref() {
  local url=${1:? <url> parameter is missing}
  local kind=${2:-"."}
  local nth=${3}
  local result

  nth=${nth:+"$((nth + 1))"}

  result=$(
    git ls-remote --sort version:refname "$url" | grep "$kind" |
      cut -f2 | sort --reverse --sort v
  )
  if [[ -n $nth ]]; then
    # result=$(tail -n "$nth" <<<"$result" | head -n1)
    result=$(sed -n "1p" <<<"$result")
  fi

  if [ -z "$result" ]; then return 1; else printf "%b" "$result"; fi
}

# Import a file or folder from a remote git repository
# with its history into a local repository. A new branch
# named <target> will be created to hold the imported
# artifact.
#
# Args:
#   (0) - url as the source git repository
#   (1) - branch name of source
#   (2) - path to a file or folder that should be imported
#   (3) - path to the local repository destination
#
# Returns:
#   error code 1 if something goes wrong in the process
function git::import() {
  local src=$1
  local branch=$2
  local path=$3
  local dest=$4
  local target="target"

  if [[ -z $url ]]; then
    _error "git::import: missing argument <src>"
    return 1
  fi
  if [[ -z $path ]]; then
    _error "git::import: missing argument <file>"
    return 1
  fi
  if ! git::is_repo "$dest"; then
    _error "git::import: $dest not a git repo"
    return 1
  fi

  (
    # 1- create a target branch in the new repo
    # 2- check out the other repo into a new branch
    # 3- split desired path into a temp branch
    # 4- check out target branch and add all commits in temp branch to the correct path
    cd "$dest" || return 1
    git branch "$target" &&
      git remote add tmp_upstream "$src" &&
      git fetch tmp_upstream &&
      git branch "tmp_$branch" tmp_upstream/"$branch" &&
      git checkout -f "tmp_$branch"

    # make a patch on specified path (file or folder)
    git log --pretty=email --patch-with-stat \
      --reverse --full-index --binary -m --first-parent \
      -- "$path" >/tmp/_patch
    git switch "$target"
    git am --committer-date-is-author-date </tmp/_patch

    # Subtree alternative could only target folder
    # git subtree split --prefix="$path" -b tmp_branch && \
    # git checkout -f "$target" && \
    # git subtree add --prefix="$path" tmp_branch

    # clean up
    # git branch -d tmp_branch
    git branch -d "tmp_$branch"
    git remote remove tmp_upstream
  )
  if [ $? -gt 0 ]; then
    _error "git::import: failed importing from $src"
    return 1
  fi
}
