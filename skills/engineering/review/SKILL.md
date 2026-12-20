---
name: review
disable-model-invocation: true
description: Review a diff for bugs that pass the checks and break in production. Report only, never edits. Use when the user types /review, or as the reviewer agent in /change.
argument-hint: "[base branch or commit; default: uncommitted changes]"
---

# Review

Find real bugs in the diff and report them. Don't fix anything.

## 1. Read

- Diff against the argument (a branch: its merge-base with `HEAD`), else `HEAD`. Include untracked files.
- Run `~/.claude/skills/wrap/gate-check.sh <base>`: each hit is a candidate for "weakened checks".
- If you were told what the change is for, a diff that does something else is a finding.
- Read beyond the diff: callers, consumers, guards. Most bugs sit where the diff meets unchanged code.

## 2. Look for

- **Data:** queries built from strings; check-then-write that should be atomic; migrations that break existing data; deletes with no guard.
- **Races:** find-or-create without a unique constraint; non-atomic status changes; shared state mutated without a lock; `async void` or `.Result`; unawaited promises.
- **Trust:** a new route or query with no auth/ownership check; user or LLM output rendered as HTML, run as code, or saved without checks; secrets in logs or responses.
- **New values:** a new enum/status/type or a wider input: grep every place that reads the old values and check each handles the new one.
- **Silent failures:** swallowed errors; checks that fail open; wrong status or exit code; retries or paid calls with no cap.
- **Weakened checks:** a test skipped, loosened or that can't fail; an error silenced instead of fixed.
- **Gaps:** an error path or edge case the change clearly needs.

Don't flag: style, naming, "add a comment", "consider error handling" when something already handles it, null checks a type already rules out, inputs that can't occur, hardcoded values in tests.

## 3. Check before reporting

- A finding is **critical** only if you can point to the line, name a real input that triggers it, and trace it to the failure, after checking nothing upstream prevents it. Otherwise it's **minor**, or drop it.
- Grep for the same bug elsewhere; list those places under the one finding.
- Not sure it's real? Drop it. "No findings" is a fine result.

## 4. Report

```
Review: N findings (X critical)

[critical] path:line: what breaks, for which input
  How: trigger → failure
  Also: other/path:line
  Fix: one line
```

Nothing found: `Review: no findings.` No preamble or praise.
