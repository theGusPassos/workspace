# Corrections

Logged when the user corrects Claude. `/retro` reads this, fixes repeats, and removes what it fixed.

- 2026-12-08 · harness · Went deep on one item without a visible plan; other planned items got lost in scrollback.
- 2026-12-08 · workout-app · Added a useless comment restating a style tweak (SetTable column widths) with example values
- 2026-12-08 · workout-app · Left the emulator running after screenshots; close it when done
- 2026-12-08 · harness · Scoped the feature/QA loop to workout-app and made it the default; it's meant for all projects and opt-in per request
- 2026-12-08 · workout-app · Browser check impossible (no Chrome tools): reported it at the end instead of asking first; never said no evaluator/QA ran
- 2026-12-08 · harness · /bootstrap said 'run after scaffold' but had no rule for an empty folder; it scaffolded role-quando, and I'd claimed it only sets up the harness
- 2026-12-08 · workout-app · User pasted a spec meant for /change without typing the command; I built it directly instead of asking "/change or build directly?" before starting
- 2026-12-08 · workout-app · /change: ran my own ad-hoc browser check (own Playwright install and scripts, not ## Validate) next to the evaluator's, and tried pkill -f SimpleRoutine.Api near the live server
- 2026-12-08 · workout-app · Opened QA screenshots myself during /change; reviewing screenshots is the user's job
- 2026-12-08 · harness · /setup: rewrote step 3 against AGENTS.template.md after flagging it was deleted, instead of asking first; steps.sh refs broken too
