---
name: bootstrap
description: Set up a project for agent work (AGENTS.md, check command, pre-commit hook, SETUP.md for what's left). Opt-in, only when the user types /bootstrap.
disable-model-invocation: true
argument-hint: "[project dir, default: cwd]"
---

# Bootstrap

Run after the stack's scaffold (`npm create`, `dotnet new`, …): a check command needs real code to check. Safe to re-run; do only what's missing.

## 1. Inspect
Git, stack files (`package.json`, `*.csproj`, `Cargo.toml`, …), AGENTS.md, CLAUDE.md, SETUP.md. If SETUP.md exists, its items are the work.

## 2. Ask
Only what the files don't answer, following spec-interview's "Per point" rules (`~/.claude/skills/spec-interview/SKILL.md`):
- what the project is, in one or two lines, and its main parts;
- how to run it.

## 3. Check command
One `check` entry where the stack keeps commands (npm script, Makefile, …), running the typecheck, lint and tests that exist. Run it; it must pass before going on. If the stack has an install hook, enable the git hook there so it runs for every dev (npm: `"prepare": "git config core.hooksPath .githooks"`).

## 4. Files
Run `~/.claude/skills/bootstrap/bootstrap.sh "<check command>"` from the project root. It sets up git, `changes/` in `.gitignore`, CLAUDE.md importing AGENTS.md and `.githooks/pre-commit`, and prints what it changed.

AGENTS.md: from [AGENTS.template.md](AGENTS.template.md), filled only from the answers and the files. Drop rows for docs that don't exist and comments for filled sections. Invent nothing: each line costs context in every session, and generated guides don't raise agent success (Gloaguen et al., "Evaluating AGENTS.md", 2026). An existing AGENTS.md is the user's prose: propose changes.

## 5. SETUP.md
What can't be done yet, one line each with what it waits for:

    # Setup
    Left from /bootstrap; re-run it to continue. Delete this file when empty.
    - `## Validate` in AGENTS.md: needs a runnable app
    - `docs/glossary.md`: once the domain has terms
    - `docs/design.md`: if it gets a UI

Remove an item once done; delete the file when empty. It's committed, so other machines see it.

## 6. Commit
Via ship. Report what was set up, the check output, and what's left in SETUP.md.
