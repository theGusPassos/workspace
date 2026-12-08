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
Write `changes/<name>.json`, name from the user's own words. Print the path.

    {
      "type": "feature | bug",
      "description": "what to build; for a bug: what happens vs. expected",
      "steps": ["observable step a user can run; include failure cases; for a bug: the repro, now passing"],
      "passes": false,
      "findings": []
    }

JSON because models are less likely to rewrite it than Markdown (Anthropic, "Effective harnesses for long-running agents").
Owners: `description` and `steps` are fixed once the user approves; `passes` and `findings` are evaluator only.

Ask what's unclear following spec-interview's "Per point" rules (`~/.claude/skills/spec-interview/SKILL.md`). Show `description` and numbered `steps` in chat for the user's OK.

## 3. Code
Don't edit the change file. If a step looks wrong, ask the user. Run the check command before handing off.

## 4. Evaluate
Spawn the `evaluator` agent with only the change file path; no summary of what you did. On fail, fix against the findings and re-run. After 2 fails, stop and report to the user.

## 5. Done
On `"passes": true`: show the user, commit via ship, delete the change file.
