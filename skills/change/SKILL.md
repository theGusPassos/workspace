---
name: change
description: Build one feature or bug fix with a change file and a separate QA agent. Opt-in, only when the user types /change.
disable-model-invocation: true
argument-hint: "[what to build or fix]"
---

# Change

One change → a change file that defines done → code → evaluator agent decides pass/fail.

## 1. Setup
- `## Validate` in AGENTS.md / CLAUDE.md (how to start and drive the app); if missing, ask the user and add it.
- `changes/` in `.gitignore`; add it if missing.

## 2. Change file
Write `changes/<name>.md`, name from the user's own words. Print the path.

    # Change: <name>
    type: feature | bug
    status: failing        <!-- evaluator only -->

    ## Request             <!-- fixed after approval; for a bug: what happens vs. expected -->
    ## Verify              <!-- fixed after approval; numbered, observable steps, include failure cases; for a bug: the repro steps, now passing -->
    ## QA findings         <!-- evaluator only, newest first -->

Ask what's unclear following spec-interview's "Per point" rules (`~/.claude/skills/spec-interview/SKILL.md`). Wait for the user's OK on Request + Verify.

## 3. Code
Don't edit Request, Verify, status or QA findings. If a Verify step looks wrong, ask the user. Run the check command before handing off.

## 4. Evaluate
Spawn the `evaluator` agent with only the change file path; no summary of what you did. On fail, fix against the findings and re-run. After 2 fails, stop and report to the user.

## 5. Done
On `status: pass`: show the user, commit via ship, delete the change file.
