---
name: change
disable-model-invocation: true
description: Build one feature or bug fix with a change file, an implementer agent and a separate QA agent. Use only when the user asks for it, e.g. says yes to a suggested /change.
argument-hint: "[what to change, if we haven't discussed it]"
---

# Change

One change → a change file that defines done → implementer agent codes it → evaluator agent checks it → reviewer agent reads the code → user reviews.
You orchestrate: talk to the user, own `state`, spawn the agents. Don't write the code yourself.

## 1. Setup
- `## Validate` in AGENTS.md / CLAUDE.md, with commands to start a fresh app and stop it. If missing, build them as step 6 of the setup skill says (`~/.claude/skills/setup/SKILL.md`).
- `changes/` in `.gitignore`; add it if missing.

## 2. Change file
Before writing, make sure you understand the problem and the steps; ask about anything unclear. Ask for the OK in one question that shows `description`, `why` and the numbered `steps` (QA runs exactly these), plus, if the change touches UI, whether QA should take screenshots; otherwise `screenshots` is false. Write the file after the OK; from then on `description`, `steps` and `screenshots` are fixed.

Write `changes/<name>/state.json`, name from the user's own words.

    {
      "state": "implementing | in_review | waiting_approval | waiting_information",
      "description": "what to build; for a bug: what happens vs. expected",
      "why": "the reason, if there is one",
      "steps": ["observable step a user can run; include failure cases; for a bug: the repro, now passing"],
      "screenshots": true,
      "issues": [{
            "id": 1,
            "source": "step N | extra | review | user",
            "finding": "",
            "status": "open | fixed | wontfix"
        }]
    }

Also write `changes/<name>/implementation.md`: the approach agreed in the conversation (files, decisions, docs it follows), if any, and a `Seams:` line with the test seams the user agreed (propose them per the `tdd` skill), or `none` for changes with no logic. Only the implementer reads it; keep it out of `state.json` so QA doesn't inherit the plan.

## 3. Code
Set `state` to `implementing`. Spawn the `implementer` agent with only the change file path. On a re-run, SendMessage the same implementer if it's still around (it knows the code); otherwise spawn a new one. If it replies blocked, set `waiting_information`, ask the user, add the answer to `implementation.md`, and spawn it again.

## 4. Evaluate
Set `state` to `in_review`. Stop and start the app as `## Validate` says, in the background, for the parts the steps touch; fresh each round, so QA gets the new code and clean data. Spawn a new `evaluator` each round (one that remembers the last round re-checks less) with only the change file path and the URLs; no summary of the work. With `Seams: none`, pass `model: sonnet`: nothing subtle to judge. On fail, back to 3. After 2 fails, set `waiting_information` and report to the user.

## 5. Code review
Once QA passes, and only if `Seams` in `implementation.md` isn't `none`: spawn the `reviewer` agent with only the change file path. Once per change, not per round: a re-run after the user's fixes doesn't review again. Add each finding to `issues` as `source` `review`, `status` `open`, the finding's line(s) as `finding`. Like `extra`, they don't fail the change; the user decides.

## 6. User check
Set `waiting_approval`: show the user each step with its evidence from the evaluator's reply, screenshots opened as `## Validate` says (default: list the paths), and each `extra` and `review` issue by id. Leave the app running so the user can try it. QA passing isn't done; the user's OK is.
- Not OK, or an `extra` or `review` issue to fix → add or re-source it as `source` `user`, the user's words as `finding`; back to 3.
- OK → stop the app, commit via wrap, delete `changes/<name>/`.
