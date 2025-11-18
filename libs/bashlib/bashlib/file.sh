#####################################################################
#  FILES
#####################################################################

# Test if a path is relative to a target path.
#
# Args:
#   (1) a path to test
#   (2) the targeted directory
#
# Returns:
#    code 0 if path is relative to target, otherwise 1
function file::relative_to() {
  local path
  local target

  path=$(realpath -e "$1")
  target=$(realpath -e "$2")

  if [[ "$path" == "$target"* ]]; then
    return 0
  else
    return 1
  fi
}

# Backup a file in place.
#
# Make a copy of the file with a timestamp appended to the name.
#
# Args:
#   (1) file to backup
#
# Returns:
#   error code 1 if the file does not exist
function file::backup() {
  local file=$1

  if [ -z "$file" ]; then
    _error "missing file argument"
    return 1
  elif [ -f "$file" ]; then
    stamp=$(date +%d-%m-%Y-%s)
    cp "$file" "$file.bak-$stamp"
    return 0
  else
    return 1
  fi
}

# Copy a file making a backup of destination
# if it exists before overwriting.
#
# Args:
#   (1) file to copy
#   (2) destination file
#
# Returns:
#   error code 1 if the file does not exist
function file::cp_safe() {
  local src=$1 dest=$2

  if [ -z "$src" ] || [ -z "$dest" ]; then
    _error "missing src or dest argument"
    return 1
  elif [ ! -e "$src" ]; then
    _error "<$src> does not exist!"
    return 1
  elif [ -e "$dest" ]; then
    file::backup "$dest"
  fi
  cp "$src" "$dest"
}

#####################################################################
#  LINKS
#####################################################################

# resolve a link until the file is no longer a symlink
function link::resolve() {
  local file=$1

  if [ -z "$file" ]; then return 1; fi

  while [ -L "$file" ]; do
    dir=$(cd -P "$(dirname "$file")" >/dev/null 2>&1 && pwd)
    file=$(readlink "$file")
    # if $SOURCE was a relative symlink,
    # we need to resolve it relative to
    # the path where the symlink file was located
    [[ $file != /* ]] && file=$dir/$file
  done
  echo "$file"
}

# Finds symbolic links in location.
#
# Args:
#   (1) path to a directory, default to pwd
#   (2) depth to traverse from base location, default to 1
#
# Outputs:
#   echo the symbolic links matching the pattern,
#   one per line.
#
function link::find() {
  local where=${1:-"$(pwd)"}
  local depth=${2:-1}
  local link file

  (
    shopt -s dotglob
    for file in "${where}"/*; do
      if [[ -L ${file} ]]; then
        echo "${file}"
        continue
      fi
      if [[ $depth -gt 1 ]] && [[ -d $file ]]; then
        link::find "${file}" $((depth - 1))
      fi
    done
  )
}

function link::find_broken() {
  local where=${1:-"$(pwd)"}
  local depth=${2:-1}
  local links real

  links="$(link::find "${where}" "${depth}")"

  while IFS= read -r link; do
    real=$(link::resolve "${link}")
    if [[ ! -e ${real} ]]; then
      echo "${link}"
    fi
  done < <(printf '%s\n' "$links")
}

# Update a symlink.
#
# If the <link> is a file it will be backup in place
# and a link will be created pointing to the <target>.
# If <link> is an existing symlink it will be replaced
# and if it does not exists a new link will be created.
# In all other case link::update will return with an error.
#
# Args:
# 	(1) target the link will point to
# 	(2) path where the link will be created or updated
#
# Outputs:
#   echo the taken actions on stdout.
function link::update() {
  local target link

  target=$1
  link=$2

  # only link against file or directory
  if [ ! -f "$target" ] && [ ! -d "$target" ]; then
    _error "target <${target}> is not valid!"
    return 1
  fi

  if [ -f "$link" ] && [ ! -L "$link" ]; then
    # regular file
    stamp=$(date +%d-%m-%Y-%s)
    echo "backup <$link> before making a new symbolic link..."

    if [ ! -w "$link" ] || [ ! -w "$(dirname "$link")" ]; then
      cp "$link" "$link.bak-$stamp"
    else
      sudo cp "$link" "$link.bak-$stamp"
    fi
  elif [ -L "$link" ]; then
    # symbolic link
    echo "updating symbolic link <$link>..."

    if [ ! -w "$link" ] || [ ! -w "$(dirname "$link")" ]; then
      sudo rm "$link"
    else
      rm "$link"
    fi
  elif [ ! -a "$link" ]; then
    echo "creating symbolic link <$link>..."
  else
    _error "error! can't update $link"
    return 1
  fi

  if [ ! -w "$(dirname "$link")" ]; then
    sudo ln -s "$target" "$link"
  else
    ln -s "$target" "$link"
  fi
}

#####################################################################
#  PROGRAM
#####################################################################

# Echo the version of a program if it is installed.
#
# Args:
#     (1): name of the program
#     (2): flag to pass to the program to get its version
#          default: --version
#
# Outputs:
#     version of the program if it is installed
#
# Returns:
#     error code 1 if program is not installed
function program::version() {
  local program=$1 flag=${2:-"--version"}

  program=$(link::resolve "$program")
  if ! command -V "$program" >/dev/null 2>&1; then
    return 1
  else
    version::parse "$($program "$flag")" | sed -n '1p'
  fi
}
