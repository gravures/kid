#####################################################################
#  ARRAY PROCESSING
#####################################################################

# Join an array into a string.
#
# local array=(paris, zanzibar, moscow, alberta)
# str=$(array::join array ' | ')
#
# see: https://dev.to/meleu/how-to-join-array-elements-in-a-bash-script-303a
#
# Args:
#   (1) array reference to join
#   (2) string delimiter, default to space
function array::join() {
	local -n _array=$1 
	local delimiter=${2:-" "}
	local tmp

	# printf %s "${_array[@]/#/$delimiter}" | sed "s/^$delimiter//"
	tmp=$(printf %s "${_array[@]/#/$delimiter}")
	echo "${tmp/#$delimiter/}"
}


# Sort an array in place.
#
# local array=(paris, zanzibar, moscow, alberta)
# array::sort array
# declare -p array
#
# Args:
#   (1) an array reference to sort
function array::sort() {
	local -n tosort=$1

	# IFS=$'\n' tosort=($(sort <<<"${tosort[*]}")) ; unset IFS
	# readarray -t tosort < <(for a in "${tosort[@]}"; do echo "$a"; done | sort)
	readarray -t tosort < <(printf '%s\0' "${tosort[@]}" | sort -z | xargs -0n1)
}
