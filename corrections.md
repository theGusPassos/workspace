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
- 2026-12-08 · harness · ticked Tooling items too when told 'set everything on harness as done'; should have scoped to the harness section or asked
- 2026-12-08 · home · recommended sidekick.nvim for agent orchestration; it's a side-assistant, not a fully agentic orchestrator
- 2026-12-09 · ricing · Tokyo Night wallpaper grade too weak (22% blend), colours didn't read as the palette
- 2026-12-09 · ricing · Diagnosed terminal contrast from a transparent window screenshot, judged it flattened onto white; blamed opacity when a KWin rule makes focused Konsole opaque
- 2026-12-09 · workout-app · Phone QA set to tests-only (user picked option b, but meant only 'no screenshots'); QA should drive the app, not just review code
- 2026-12-09 · china · Suggested food/dishes in the itinerary; user doesn't want food recommendations
- 2026-12-10 · workout-app · Recommended a workout-letter 'A' logo; meaningless to anyone outside the app, logo must read as training at a glance
- 2026-12-10 · workout-app · Claimed 'Another Workout' keeps the 'yet another app' joke; dropping 'app' loses it
- 2026-12-10 · workout-app · Calendar "only one mark" meant one dot for any data that day; I kept a separate intake dash
- 2026-12-10 · workout-app · Asked to remove calorie bands from the web Body top; I also removed the pinned panels the user liked
- 2026-12-11 · workout-app · proposed swapping the Body Pin text button for a plain icon button; user wants text buttons, just smaller
- 2026-12-11 · workout-app · Said "Keep Form" had no fitness app after checking only GitHub/domains; a Play search found a KeepForm app and gyms
- 2026-12-11 · workout-app · Sized the Android launcher icon from a mockup tile instead of the adaptive-icon safe zone; it looked smaller than other apps
- 2026-12-11 · workout-app · changed demo seed code (seed.ts + test) on a README task; the code change was buried in a list, user approved 'fix it' without seeing it
- 2026-12-11 · harness · explained the gate-check proposal by its mechanism instead of saying plainly what would be added; user had to ask twice
