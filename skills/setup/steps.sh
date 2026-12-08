#!/usr/bin/env bash
# Stack-independent parts of /setup. Idempotent; never overwrites existing files.
# Usage: steps.sh repo | steps.sh hook "<check command>"
set -euo pipefail

repo() {
  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    git init -q -b main
    echo "created git repo"
  fi
  if ! grep -qxF 'changes/' .gitignore 2>/dev/null; then
    echo 'changes/' >> .gitignore
    echo "added changes/ to .gitignore"
  fi
  if [ ! -e CLAUDE.md ]; then
    printf '@AGENTS.md\n' > CLAUDE.md
    echo "created CLAUDE.md"
  elif ! grep -qxF '@AGENTS.md' CLAUDE.md; then
    echo "CLAUDE.md exists without @AGENTS.md: left as is"
  fi
}

hook() {
  local check="$1"
  if [ ! -e .githooks/pre-commit ]; then
    mkdir -p .githooks
    printf '#!/usr/bin/env bash\n# Skip once with `git commit --no-verify`.\nset -e\n%s\n' "$check" > .githooks/pre-commit
    chmod +x .githooks/pre-commit
    echo "created .githooks/pre-commit"
  fi
  if [ "$(git config core.hooksPath || true)" != .githooks ]; then
    git config core.hooksPath .githooks
    echo "set core.hooksPath"
  fi
}

case "${1:-}" in
  repo) repo ;;
  hook) [ -n "${2:-}" ] || { echo "usage: steps.sh hook \"<check command>\"" >&2; exit 2; }; hook "$2" ;;
  *) echo "usage: steps.sh repo | steps.sh hook \"<check command>\"" >&2; exit 2 ;;
esac
