#####################################################################
#  SHELL FUNCTIONS
#####################################################################

# Is shell interactive?
# 
# Returns:
#   0 if the shell is interactive 1 otherwise
function shell::interactive() {
    if [[ $(expr index "$-" i) -gt 0 ]] ; then
        return 0
    else
        return 1
    fi
}


# Echo shell type.
#
# Outputs:
#   interactive mode and login type
function shell::probe() {
    local type login

    type='interactive'
    login='login'

    if ! tty -s; then 
        type='non-interactive' 
    fi

    # shellcheck disable=SC2069
    if ! echo "$0" | grep -e ^\- 2>&1 1>/dev/null; then 
        login='non-login' 
    fi
    echo "$type;$login"
}

# Loads larger font on tty.
function shell::bigfont () {
    if [ "$TERM" == "linux" ] && [ "$(shell::interactive)" ] ; then
	    sleep 1 
	    setfont Lat2-Terminus32x16.psf.gz
    fi
}


# _test_pipe () {    
#     if  [ ! -t 0 ] ; then
#         echo "reading from pipe..."
#     elif [ -n "$1" ] ; then
#         echo "unroll reading from file..."
#     else 
#         echo "no data provided!"
#         return 1
#     fi
# }