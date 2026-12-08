# Harness plan

## Target design

State lives in files, not chat. Builder and checker are separate agents, because an agent grading its own work passes it too easily.

1. **Request → feature file** in `features/<name>.md`: what, plus `verify` steps. It is the plan I approve. Deleted once verified and committed.
2. **Builder** implements it.
3. **`npm run check`** (pre-commit hook) catches what a machine can.
4. **Evaluator** (global agent) reads the project's AGENTS.md Commands + `## Validate`, runs the verify steps on the real app, reports pass/fail with evidence. Never edits code.
5. **ship** reviews the diff against the rules, then commits.
6. **Corrections log + `/retro`** turn repeated mistakes into checks or rules.

## Harness
- [x] Global CLAUDE.md: review, Workflow, Writing, Honesty
- [x] Corrections log + `/retro` reads it
- [x] `/retro` over workout-app (fixes 2, 4 applied; 1 became the pre-commit check)
- [x] Project CLAUDE.md with a check command (workout-app)
- [x] workout-app: `npm run check` + git pre-commit hook (`.githooks/`), runs for every dev
- [x] Review own skills: ship runs before every commit, retro takes a project dir
- [ ] CLAUDE.md: request → feature file with verify steps; done = verified
- [ ] workout-app: `## Validate` section in AGENTS.md
- [ ] Evaluator agent (`~/.claude/agents/evaluator.md`)
- [ ] Try the full loop on one real workout-app request
- [ ] New-project bootstrap: `spec-interview`, AGENTS.md, `check`, pre-commit, Validate, `features/`
- [ ] Parallel work: one git worktree per agent (last; only for independent tasks)

## Tooling
- [ ] Learn tmux basics, use it as the base layer
- [ ] Hooks → tmux window status + desktop notification (working / needs me / done)
- [ ] Keyboard copy: Alacritty vi mode or tmux copy-mode-vi
- [ ] Open a long reply in nvim
- [ ] Later: decide whether a custom tool is still needed
