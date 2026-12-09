---
name: setup
description: Start a new project, or continue one, step by step through SETUP.md (repo, requirements, architecture, scaffold, harness, validate). Opt-in, only when the user types /setup.
disable-model-invocation: true
argument-hint: "[project name, for a new project]"
---

# Setup

A project goes through the steps below, tracked in `SETUP.md` at its root. Each run does the next unchecked step, ticks it, commits via ship, and stops: the user decides when to go on.

## Start
- SETUP.md exists: do its next unchecked step.
- Existing project without SETUP.md: write it, ticking what's already done (a scaffold, a check command, …). Show it and stop.
- Otherwise: step 1, with the argument as the project name (ask if missing).

    # Setup
    Run /setup to do the next step. Delete this file when all are checked.
    - [ ] Repo and first questions
    - [ ] Requirements: /spec-interview docs/requirements.md
    - [ ] Architecture: parts and stack, from the requirements
    - [ ] Scaffold
    - [ ] Harness: check command, pre-commit hook
    - [ ] Validate: how QA runs the app

When every box is checked, delete SETUP.md in the last step's commit.

## 1. Repo and first questions
- Create `~/projects/<name>` and run `~/.claude/skills/setup/steps.sh repo` there (git, `changes/` in `.gitignore`, CLAUDE.md importing AGENTS.md).
- Ask one at a time, nothing technical: what it is; who uses it; where and when; the 3–5 things it must do.
- `docs/requirements.md`: the answers as a rough feature list, in the user's words.
- AGENTS.md from [AGENTS.template.md](AGENTS.template.md) with the Project line filled; drop rows for docs that don't exist.

## 2. Requirements
Run the spec-interview skill on `docs/requirements.md`, in place. Done when the user says so.

## 3. Architecture
From the requirements and the interview's architecture constraints, propose the parts (clients, server, where data lives, sync, auth, hosting), then 2–3 stacks that fit, with a recommendation and why. One decision at a time; the user picks. Write `docs/architecture.md`: each decision with its reason, nothing else. Add its row to AGENTS.md.

## 4. Scaffold
The stack's official tool (`npm create`, `sv create`, `dotnet new`, …). Remove demo code. Commit it on its own, before any harness files.

## 5. Harness
- One `check` entry where the stack keeps commands (npm script, Makefile, …), running the typecheck, lint and tests that exist. Run it; it must pass.
- `~/.claude/skills/setup/steps.sh hook "<check command>"`. If the stack has an install hook, enable the git hook there too so it runs for every dev (npm: `"prepare": "git config core.hooksPath .githooks"`).
- AGENTS.md Commands: run, test, typecheck, lint, check.

## 6. Validate
Needs something to drive (a screen, an endpoint). Until then say so and leave it unchecked; the first `/change` builds one. Then ask how to start it with throwaway data, drive it, and show evidence, and write AGENTS.md `## Validate`.

## AGENTS.md
Fill only from the user's answers and the files; invent nothing. Each line costs context in every session, and generated guides don't raise agent success (Gloaguen et al., "Evaluating AGENTS.md", 2026). An existing AGENTS.md is the user's prose: propose changes.
