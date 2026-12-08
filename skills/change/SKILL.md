---
name: change
description: Build one feature or bug fix with a change file and a separate QA agent. Opt-in, only when the user types /change.
disable-model-invocation: true
argument-hint: "[what to build or fix]"
---

# Change

One change → a change file that defines done → code → evaluator agent decides pass/fail.

## 1. Setup
- `## Validate` in AGENTS.md / CLAUDE.md: how to start the app, drive it, and show evidence to the user. If missing, ask the user and add it.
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
Owners: `description` and `steps` are fixed once the user approves; `passes` and `findings` are evaluator only, except to record the user's verdict (step 5).

Ask what's unclear following spec-interview's "Per point" rules (`~/.claude/skills/spec-interview/SKILL.md`). Show `description` and numbered `steps` in chat for the user's OK.

## 3. Code
Don't edit the change file. If a step looks wrong, ask the user. Run the check command before handing off.

## 4. Evaluate
Spawn the `evaluator` agent with only the change file path; no summary of what you did. On fail, fix against the findings and re-run. After 2 fails, stop and report to the user.

## 5. User check
On `"passes": true`: show the user each step with its evidence from `changes/<name>/`, opened as `## Validate` says (default: list the paths). QA passing isn't done; the user's OK is.
- OK → commit via ship, delete `changes/<name>.json` and `changes/<name>/`.
- Not OK → add the user's words to `findings` as `"<date> user: ..."`, set `passes` to false, back to 3.
