#!/usr/bin/env bash
# Stop hook: run the project's .claude/check.sh before Claude may finish.
# A project opts in by having that script; it should exit non-zero on failure.
set -uo pipefail

input=$(cat)
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
check="$root/.claude/check.sh"
[ -x "$check" ] || exit 0
cd "$root"

# Skip when nothing changed since the last passing run, so question-only turns stay instant.
fingerprint=$( { git rev-parse HEAD; git diff HEAD; git ls-files -o --exclude-standard -z | xargs -0r md5sum; } 2>/dev/null | md5sum | cut -d' ' -f1)
state="$(git rev-parse --git-dir)/claude-check-ok"
[ "$(cat "$state" 2>/dev/null)" = "$fingerprint" ] && exit 0

if out=$("$check" 2>&1); then
  echo "$fingerprint" > "$state"
  exit 0
fi

out=$(printf '%s' "$out" | tail -c 4000)
# Second failure in a row: let Claude stop (avoids an endless loop) but tell the user.
if [ "$(jq -r '.stop_hook_active // false' <<<"$input")" = true ]; then
  jq -n --arg m "Checks still failing:
$out" '{systemMessage: $m}'
else
  jq -n --arg r "Checks failed (.claude/check.sh). Fix them before finishing:
$out" '{decision: "block", reason: $r}'
fi
