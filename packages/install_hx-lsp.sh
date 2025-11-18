# shellcheck disable=SC2034
REPO=https://github.com/erasin/hx-lsp.git
PROGRAM='hx-lsp'

source ./dist/packages/__cargo_git_install__.sh
unset LOCK

# FIXME: problem with output of hx-lsp --version, rust panic
