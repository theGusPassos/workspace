---
name: setup
disable-model-invocation: true
description: Guide a project through its setup checklist in SETUP.md (overview, repo, agent files, product, architecture, data model, scaffold, harness, validate), one step per session, teaching why each step exists. Use when the user types /setup, starts a new project, or asks for help with a setup step (e.g. "help me set up the harness") in a project that has a SETUP.md.
argument-hint: "[step, or project name for a new project]"
---

# Setup

`SETUP.md` at the project root is the checklist: a project counts as set up when every step's **Done when** holds. This skill is the guide, not a script. Steps can happen across many sessions, out of order, and some are done by the user without it.

## Start
- No SETUP.md, new project: start at step 1. The argument, if given, is a working name; step 2 settles it.
- No SETUP.md, existing project: write it, ticking each step whose Done when already holds. Show it and stop.
- SETUP.md exists: tick any unchecked step whose Done when now holds (done elsewhere), then show what's left. Help with the step the argument or user names; otherwise offer the next unchecked one. Don't start a step unasked.

## Per step
1. Teach first: the step's why, and what a good result looks like, in a few lines.
2. Ask how: do it, do it together, or the user does it and you check.
3. Work from the step's section below. Stay within the step; note anything for another step instead of doing it.
4. Check its Done when; tick it only when every part holds. Commit via ship if you made changes.

## SETUP.md

    # Setup
    Run /setup for help with any step. Delete this file once all are checked.

    - [ ] 1. Overview: what it is, who uses it, where/when, the 3–5 must-dos → docs/requirements.md
      Why: name, stack and rules all depend on this. Asked non-technically so the stack doesn't shape the product.
    - [ ] 2. Name and repo: ~/projects/<name>, git, private GitHub remote, first push
      Why: the name comes from the overview. A remote from day one backs up every commit.
    - [ ] 3. Agent files: AGENTS.md from the template, CLAUDE.md = @AGENTS.md
      Why: one guide every agent reads. Only facts the code can't show.
    - [ ] 4. Product: /spec-interview on requirements.md → docs/glossary.md
      Why: a gap found now costs a question; found in code, it costs a rewrite. The glossary is DDD's shared language: the same word in talk, docs and code.
    - [ ] 5. Architecture: parts and stack → docs/architecture.md
      Why: chosen from the requirements, not habit. Each decision has its reason so agents don't "fix" it.
    - [ ] 6. Data model: tables, relations, what the columns don't say → docs/data-model.md
      Why: every part reads these tables; settled before the scaffold so migrations aren't rewritten. Columns live in the schema code.
    - [ ] 7. Scaffold: official tool, demo removed, one runnable screen/endpoint kept
      Why: official tools give conventions agents already know. Its own commit keeps the harness diff readable.
    - [ ] 8. Harness: check command, pre-commit hook, rules as lint/tests
      Why: agents follow checks and forget prose.
    - [ ] 9. Validate: scripts/validate-up|down, AGENTS.md ## Validate
      Why: without a script, the implementer and QA each work out startup from scratch on every /change.

Steps 1–2 happen before the folder exists: keep the answers in the conversation, write SETUP.md and requirements.md in step 2, with step 1 already ticked. When every box is checked, delete SETUP.md in that commit.

## 1. Overview
Ask one at a time, nothing technical: what it is; who uses it; where and when; the 3–5 things it must do. Play back a two-line summary for the user to confirm.

Done when: the user confirmed the summary.

## 2. Name and repo
- Propose 2–3 names from the overview; the user picks. Check `~/projects/<name>` and the GitHub name are free.
- Create `~/projects/<name>`; `git init -b main`; add `changes/` to `.gitignore` (/change's working files).
- Write SETUP.md and `docs/requirements.md` (the step 1 answers as a rough feature list, in the user's words).
- GitHub publishes, so ask first: `gh repo create <name> --private --source . --push`, after the first commit.

Done when: `~/projects/<name>` is a git repo on `main` ignoring `changes/`, with SETUP.md and requirements.md committed, and (if the user wanted one) pushed to a GitHub remote.

## 3. Agent files
- `CLAUDE.md` containing only `@AGENTS.md`, so Claude and other agents read one file. If CLAUDE.md exists, propose the import instead.
- `AGENTS.md` from this template. Fill the Project line; the empty sections are filled by later steps (Where things are: 4–6, Commands: 8, Validate: 9).

```markdown
# Agent guide

For AI coding agents. Humans: [README](README.md).

## Project

<one or two lines: what it is, the main parts>

## Where things are

| Need | Read |
|---|---|

## Commands

| Command | Does |
|---|---|

## Validate

## Conventions

- **Trunk-based:** commit straight to `main` in small, working commits (checks pass). No long-lived branches.
- **One home per fact.** Each rule lives in the doc of the area that owns it; others link to it.
- **Docs hold only what the code can't show:** what an agent would get wrong or "fix", or what the user must approve changing; give the reason for rules that look removable. No rejected options, no history (git has it). Aim for about 1000 words per doc.
- **Choices made while building** go in code and tests. When a choice is the user's, ask; don't write it down unasked.
- **Use the glossary terms** exactly.
- **Rules go in checks first.** If a test, lint, type or hook can enforce a rule, add that in the same commit instead of writing it down.
- **Few, short comments:** only a non-obvious why, or a link to the rule's doc. No restating the code or copying a doc's rules into it, no history.
- Short and concrete: bullets and tables, no filler.
```

Done when: CLAUDE.md imports AGENTS.md, and AGENTS.md's Project line is filled in.

## 4. Product
Run the spec-interview skill on `docs/requirements.md`, in place. Collect domain terms as they come up into `docs/glossary.md`: term, one-line meaning, and words *not* to use for it. Add its AGENTS.md row, and append to CLAUDE.md `## Domain terms` + `@docs/glossary.md` so the terms are always in context.

Done when: the user says the requirements are clear enough to design from, and glossary.md exists with its AGENTS.md row and CLAUDE.md import.

## 5. Architecture
From the requirements and the interview's architecture constraints, propose the parts (clients, server, where data lives (its shape is step 6), sync, auth, hosting), then 2–3 stacks that fit, with a recommendation and why. One decision at a time; the user picks. Write `docs/architecture.md`: each decision with its reason, nothing else. Add its AGENTS.md row.

Done when: architecture.md holds each part and the stack, each with a reason, and has its AGENTS.md row.

## 6. Data model
From the requirements, glossary and architecture, propose the tables and how they relate as a mermaid `erDiagram`, no columns. Then, one decision at a time: ids, which tables sync or are server-only, delete and archive, and each rule the columns can't show (a value with one home, time and zone handling, what must change together). Write `docs/data-model.md`: the diagram plus those rules, each with its reason. Columns go in the schema code in step 7, not here. Add its AGENTS.md row.

Done when: every table and relation is in the diagram, each non-obvious rule has its reason, the user confirmed it, and it has its AGENTS.md row.

## 7. Scaffold
The stack's official tool (`npm create`, `sv create`, `dotnet new`, …). Remove demo code but keep, per part, one thing that runs: an empty screen, a health endpoint; the first migration follows `docs/data-model.md`. Step 9 needs something to drive. Commit it on its own, before any harness files.

Done when: each part starts and shows its screen or endpoint, with no demo code, committed on its own.

## 8. Harness
- One `check` entry where the stack keeps commands (npm script, Makefile, …), running the typecheck, lint and tests that exist. Run it; it must pass.
- `.githooks/pre-commit` (executable, `set -e`, runs the check command; `--no-verify` skips it once), then `git config core.hooksPath .githooks`. If the stack has an install hook, enable the git hook there too so it runs for every dev (npm: `"prepare": "git config core.hooksPath .githooks"`).
- Rules from steps 4–6 that a lint, type or test can enforce: add them now instead of writing them down. Ask the user which rules they want.
- AGENTS.md Commands: run, test, typecheck, lint, check.

Done when: `check` passes, a commit runs it through the hook, and AGENTS.md Commands lists the commands.

## 9. Validate
- Per part QA could drive (web, API, emulator, …), ask the user: drive it, or leave it to them at the `/change` user check (e.g. a real phone)?
- `scripts/validate-up <part>`: throwaway data, seed it, start what the part needs, wait until ready, print the URLs. `scripts/validate-down` stops all it started. Run both; they must work. Agents left to work out startup from prose redo that trial and error every run.
- AGENTS.md `## Validate`: per part, the command and how to drive it; where evidence goes; what's left to the user. The script holds the how, so keep this short.

Done when: `validate-up` and `validate-down` work for every part QA drives, and AGENTS.md `## Validate` covers each part, including those left to the user. If nothing can be driven yet, say so and leave it unchecked.

## AGENTS.md
Fill only from the user's answers and the files; invent nothing. Each line costs context in every session, and generated guides don't raise agent success (Gloaguen et al., "Evaluating AGENTS.md", 2026). An existing AGENTS.md is the user's prose: propose changes.
