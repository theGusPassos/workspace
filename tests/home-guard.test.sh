#!/usr/bin/env bash
set -u
hook="$(dirname "$0")/../hooks/home-guard.sh"
fail=0

check() {
  local want=$1 dir=$2 got
  if [ "$dir" = unset ]; then
    env -u CLAUDE_PROJECT_DIR bash "$hook" </dev/null 2>/dev/null; got=$?
  else
    CLAUDE_PROJECT_DIR=$dir bash "$hook" </dev/null 2>/dev/null; got=$?
  fi
  if [ "$got" = "$want" ]; then echo "ok   $dir -> $got"; else echo "FAIL $dir -> $got (want $want)"; fail=1; fi
}

check 2 "$HOME"
check 2 "$HOME/"
check 2 "$HOME/projects/.."
check 2 unset
check 2 ""
check 2 /
check 2 /tmp
check 2 "$HOME/Documents"
check 2 "$HOME/projects-evil"
check 2 "$HOME/projects/../Videos"
check 0 "$HOME/projects"
check 0 "$HOME/projects/workspace"
check 0 "$HOME/selfhost"
exit $fail
