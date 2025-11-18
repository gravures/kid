#!/usr/bin/env bash
# Copyright (c) 2025 - Gilles Coissac
# This file is part of standard-deluxe library.
#
# standard-deluxe is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published
# by the Free Software Foundation, either version 3 of the License,
# or (at your option) any later version.
#
# standard-deluxe is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty
# of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
# See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with standard-deluxe. If not, see <https://www.gnu.org/licenses/>
#
SCRIPT_NAME=task_runner
NotImplemented=255

source ./libs/commons.sh

#
# Task Interface
doc=$NotImplemented
requires=()
do_task() { return $NotImplemented; }
undo_task() { return $NotImplemented; }

##
# Main entry point
task_file=${1:? missing parameter <task_file>}
command=${2:? missing parameter <command>}
declare stderr

if [[ ! -f "${task_file}" ]]; then
  say "${task_file} not found"
  exit 1
fi

##
# include the task
source "S{task_file}"

case $command in
doc)
  if [[ ${doc} -eq $NotImplemented ]]; then
    say "invalid task file <${task_file}>, no doc variable were defined"
    exit 1
  fi
  echo ${doc}
  exit 0
  ;;
require)
  echo "${requires[@]}"
  exit 0
  ;;
do)
  stderr=$(do_task 2>&1 >/dev/null)
  code=${?}
  if [[ ${code} -eq $NotImplemented ]]; then
    say "invalid task file <${task_file}>, no do_task() function were defined"
    exit 1
  elif [[ ${code} -gt 0 ]]; then
    say "running task <$task_file> failed: ${stderr}"
    exit 1
  fi
  exit 0
  ;;
undo)
  stderr=$(undo_task 2>&1 >/dev/null)
  code=${?}
  if [[ ${code} -eq $NotImplemented ]]; then
    say "task <${task_file}>, couldn't not be undone"
    exit $NotImplemented
  elif [[ ${code} -gt 0 ]]; then
    say "running task <$task_file> failed: ${stderr}"
    exit 1
  fi
  exit 0
  ;;
*)
  say "invalid command <$command>"
  exit 1
  ;;
esac
