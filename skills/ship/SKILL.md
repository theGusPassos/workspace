---
name: ship
description: Finish a piece of work and commit it. Runs the project's checks, re-reads the diff against the project's own conventions (comments, docs, scope), fixes what breaks them, then commits in small commits. Use when the user types /ship, or says "ship it", "wrap up and commit", "commit this, following the rules".
---

# Ship

The user invoking this is the request to commit. It is not a request to push.

## 1. Scope

- Run `git status` and `git diff` (staged and unstaged).
- Ship only the changes from this session's task. Don't stage untracked notes or scratch files (`feedback.md`, `review.md`, plans) or changes you didn't make. If you can't tell which changes are yours, ask.
- If you're not on the project's default branch, say so before committing.

## 2. Rules

Read the project's agent instructions: the root `AGENTS.md` / `CLAUDE.md`, plus the nearest one to each changed file. Take from them:
- the checks that must pass (Commands), and
- the conventions (Conventions, or similar).

If the project has none, use: typecheck, lint and tests if they exist, plus the checklist below.

## 3. Checks

- Run the required checks for the areas the diff touches.
- Fix failures the change caused.
- If a failure was there before the change, report it and leave it alone.
- If a check still fails, stop. Don't commit; report what fails.

## 4. Self-review the diff

Read every added line. Fix what breaks a rule:

- **Comments:** only a non-obvious *why* or a link to a rule's doc. Not what the code says. No history ("instead of", "now", "fixed", "used to"). Still true for every caller.
- **Docs:** follow the project's doc rules. By default: only what the code can't show, one home per fact, no history, no rejected options, use the glossary terms.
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
- anything not verified (for example, "not looked at on a device").
