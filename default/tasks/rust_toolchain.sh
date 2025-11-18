# dpkg_eternal_log Deby Task
#
# * task should set a doc variable to a one line docmentation string
# * do only one thing in a task
# * tasks should ideally not rely on programs or resources not
#   available on the base system
# * if a task needs uncommon .deb packages to be installed,
#   task should define a require variable as an array
#   of those dependencie's name
# * do_task and undo_task should be idempotent (calling those
#   functions multiple time should not hurt and result in the
#   same system state)
# * if a task couldn't be undone, undo_task() should not
#   be defined at all in this task file
#
requires=()
doc="install rustup for the current user to manage rust toolchains."

do_task() {
  if ! command -v rustup &>/dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
  fi
}

undo_task() {
  if command -v rustup &>/dev/null; then
    rustup self uninstall
  fi
}
