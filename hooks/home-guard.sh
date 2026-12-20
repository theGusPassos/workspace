#!/usr/bin/env bash
# PreToolUse: refuse every file and shell tool unless the session started under
# ~/projects or ~/selfhost. The start directory is a working directory, so the
# built-in read/write blocks and the sandbox would otherwise open whatever tree
# it was started in (~, /, ~/Documents). Uses the start directory, not the
# hook's cwd, which follows `cd`.
start=$(realpath -m -- "${CLAUDE_PROJECT_DIR:-$HOME}")
for root in "$HOME/projects" "$HOME/selfhost"; do
  root=$(realpath -m -- "$root")
  [[ $start == "$root" || $start == "$root"/* ]] && exit 0
done
echo "[home-guard] Session started in $start. Restart Claude under ~/projects or ~/selfhost." >&2
exit 2
