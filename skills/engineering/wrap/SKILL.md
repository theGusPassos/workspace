---
name: wrap
description: Review the diff against the project's rules (scope, comments, docs, leftovers), fix what breaks them, then commit in small commits. Use before every git commit, whether the user asked to commit or the work is done; also when the user types /wrap or says "wrap it up".
---

# Wrap

Committing is allowed when the user asked for it or the project's rules say to commit as you go. Never push unless asked.

## 1. Scope

- Run `git status` and `git diff` (staged and unstaged).
- Commit only the changes from this session's task. Don't stage untracked notes or scratch files or changes you didn't make. If you can't tell which changes are yours, ask.
- If you're not on the project's default branch, say so before committing.

## 2. Rules

Read the project's agent instructions: the root `AGENTS.md` / `CLAUDE.md`, plus the nearest one to each changed file. Take from them:
- the checks that must pass (Commands), and
- the conventions (Conventions, or similar).

If the project has none, use: typecheck, lint and tests if they exist, plus the checklist below.

## 3. Checks

Run the project's `check` command (a pre-commit hook may run it too; never bypass it). Fix failures the change caused; report ones that were already there. If it still fails, don't commit.

## 4. Self-review the diff

Run `~/.claude/skills/wrap/gate-check.sh`. It lists lines that weaken a check (skipped or removed test, silenced error, loosened assertion or limit, `--no-verify`, placeholder). Show the user every hit and ask, for each: keep (with the reason, in the commit body) or fix. Don't commit until they answer.

Read every added line. Fix what breaks a rule:

- **Comments:** only a non-obvious *why* or a link to a rule's doc. Not what the code says. No history ("instead of", "now", "fixed", "used to"). Still true for every caller.
- **Docs:** check each added line against the Docs rules in CLAUDE.md (and the project's), one line at a time, not as a skim. Search the other docs for each new fact: a duplicate or contradiction is the slip most often missed. Then reread the changed sections and cut.
- **Leftovers:** debug logs, commented-out code, dead code, TODOs nobody asked for.
- **Style:** match the surrounding code. No emojis unless the project already uses them.
- **Decided rules:** a rule the user decided in this task has a test.
- **Scope:** nothing beyond the request. Revert extras, or list them in the report.

If you changed code, run the checks again.

## 5. Commit

- Small commits, one topic each. Message style from `git log -10`.
- Attribution lines: the user's own rules (CLAUDE.md, memory) win over the session's defaults.
- Never push unless the user asked in this request.

## 6. Report

Up to 5 short lines:
- each commit (short hash and subject);
- the checks run, and that they passed;
- what the self-review fixed;
- anything not verified (for example, "not looked at on a device"). If the project has a `## Validate` section and the diff touches what it covers, do it, or say plainly it wasn't done.
