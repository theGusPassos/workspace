#!/usr/bin/env bash
# Lists diff lines that weaken a check instead of fixing the code.
# Patterns from gstack's review/gate-integrity.md (MIT).
# Usage: gate-check.sh [base]   (default: HEAD, i.e. staged + unstaged + untracked)
# Prints "path:line  kind: text" per hit; prints nothing when clean. Always exits 0.
set -uo pipefail

base="${1:-HEAD}"
cd "$(git rev-parse --show-toplevel)" || exit 0

{
  git diff -U0 --no-color "$base"
  # Untracked files count as fully added.
  git ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
    git diff -U0 --no-color --no-index /dev/null "$f"
  done
} 2>/dev/null | awk '
  BEGIN { TESTDEF = "^[-+][ \t]*((it|test|describe)(\\.(each|skip|only))?\\(|x(it|test|describe)\\(|func Test|def test_|\\[(Fact|Theory|Test|TestMethod)\\])" }
  function is_test(p) { return p ~ /(^|\/)(tests?|__tests__|spec)\// || p ~ /([._-](test|spec)\.[a-z]+|_test\.go|Tests?\.cs)$/ }
  function hit(kind, text) { sub(/^[+-][ \t]*/, "", text); printf "%s:%d  %s: %s\n", file, (kind ~ /removed/ ? oldln : newln), kind, substr(text, 1, 100) }
  function flush_hunk() {
    if (strict_removed && weak_added_text != "") { newln = weak_added_ln; hit("assertion loosened", weak_added_text) }
    if (rm_n > add_tests) for (i = 1; i <= rm_n; i++) printf "%s\n", rm_hits[i]
    strict_removed = 0; weak_added_text = ""; gate_removed = 0; rm_n = 0; add_tests = 0
  }

  /^diff --git/ { flush_hunk(); next }
  /^--- a\// { oldfile = substr($2, 3) }
  # Prose only mentions these patterns.
  /^\+\+\+ / { file = ($2 == "/dev/null") ? oldfile : $2; sub(/^b\//, "", file); skip = file ~ /\.(md|mdx|txt)$/; next }
  skip { next }
  /^--- / { next }
  /^@@/ {
    flush_hunk()
    split($2, o, ","); oldln = substr(o[1], 2) + 0
    split($3, n, ","); newln = substr(n[1], 2) + 0
    next
  }

  /^-/ {
    # Held until the hunk ends: a test rewritten in place is not a removal.
    if ($0 ~ TESTDEF) { t = $0; sub(/^-[ \t]*/, "", t); rm_hits[++rm_n] = sprintf("%s:%d  test removed: %s", file, oldln, substr(t, 1, 100)) }
    if ($0 ~ /(toBe|toEqual|toHaveLength|toStrictEqual)\(|assert\.Equal|Assert\.(Equal|AreEqual)|assertEqual/) strict_removed = 1
    if (tolower($0) ~ /(timeout|retries|retry|tolerance|threshold|coverage|epsilon|deadline)/) gate_removed = 1
    oldln++; next
  }

  /^\+/ {
    l = $0
    if (l ~ TESTDEF) add_tests++
    if (l ~ /\.(skip|only)\(|(^|[^a-zA-Z])x(it|describe|test)\(|@pytest\.mark\.(skip|xfail)|#\[ignore\]|t\.Skip(Now|f)?\(|@Disabled|@Ignore|XCTSkip|Skip *= *"/) hit("test skipped", l)
    if (l ~ /@ts-(ignore|expect-error|nocheck)|eslint-disable|# *type: *ignore|# *noqa|\/\/ *nolint|#pragma warning disable|SuppressMessage|#!?\[allow\(/) hit("check silenced", l)
    if (l ~ /--no-verify|\[skip ci\]|\[ci skip\]|continue-on-error: *true|allow_failure: *true/) hit("gate bypassed", l)
    if (!is_test(file) && l ~ /todo!\(|unimplemented!\(|NotImplementedError|NotImplementedException|[Nn]ot implemented|panic\("(TODO|not implemented)/) hit("placeholder", l)
    if (gate_removed && tolower(l) ~ /(timeout|retries|retry|tolerance|threshold|coverage|epsilon|deadline)[^0-9\n]*[0-9]/) hit("limit changed", l)
    if (l ~ /toBeGreaterThan|toBeGreaterThanOrEqual|toBeTruthy|toBeDefined|not\.toBeNull|assert\.(NotNil|NotEmpty|True)|Assert\.(NotNull|True|IsTrue)|assertTrue|assertIsNotNone/ && weak_added_text == "") { weak_added_text = l; weak_added_ln = newln }
    newln++; next
  }

  END { flush_hunk() }
'
exit 0
