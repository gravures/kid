# shellcheck disable=SC2034
REPO='https://github.com/zellij-org/zellij'
PROGRAM=zellij

source ./dist/packages/__cargo_git_install__.sh

function configure() {
  # BUG: workaround for <https://github.com/zellij-org/zellij/issues/4135>
  rustup override set '1.85'
  # rustup update stable
}
