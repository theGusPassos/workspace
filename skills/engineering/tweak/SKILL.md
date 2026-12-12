---
name: tweak
disable-model-invocation: true
description: Make a small change the user checks themselves in the running app: no change file, no QA agent. Use when the user types /tweak or says yes to a suggested /tweak.
argument-hint: "[what to change]"
---

# Tweak

A change small enough that the user's own look is the QA. For work worth a separate QA pass, use /change.

1. If what's wanted is unclear, ask one question. Otherwise go.
2. Make the change yourself. Spawn an agent to code it only if the user asks; give it the request and what you agreed, nothing else. Logic you build or fix: call the Skill tool with `tdd` (an agent reads `~/.claude/skills/tdd/SKILL.md` instead).
3. Run `check` (AGENTS.md Commands); it must pass.
4. Start a fresh app as `## Validate` says (seeded, if it can be). Give the user the URL and where to look; don't drive it yourself.
5. Not OK → fix, back to 3. OK → stop the app, commit via ship.

If it grows past what the user can judge by looking (data migrations, several flows), stop and suggest /change.
