#!/usr/bin/env bash
# Stack-independent setup for /bootstrap. Idempotent; never overwrites existing files.
# Usage: bootstrap.sh "<check command>"   (omit the command to skip the hook)
set -euo pipefail

check="${1:-}"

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

if [ -n "$check" ]; then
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
fi
