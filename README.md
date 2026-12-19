# workspace

My personal coding-agent configuration (Claude Code + OpenCode), version-controlled.

## Contents

- `AGENTS.md` — global instructions (who I am, environment, how I like agents to work); linked as `~/.claude/CLAUDE.md` and `~/.config/opencode/AGENTS.md`
- `settings.json` — Claude Code settings + permission allowlist
- `memory/` — persistent memory facts (`MEMORY.md` is the index)
- `skills/` — custom skills, grouped by domain (e.g. `engineering/spec-interview`)
- `agents/` — subagents, one file per agent (e.g. `evaluator.md`); the single source for both tools
- `generate-opencode-agents.py` — derives `opencode-agents/` from `agents/`
- `opencode.json` — OpenCode settings (model, permissions ported from `settings.json`)

## New project

`/setup <name>`, then `/setup` again for each next step.

## How it works

These files live here but are **symlinked** into `~/.claude/` (Claude Code) and
`~/.config/opencode/` (OpenCode), which is where each tool actually reads them.
Editing them here updates the live config. `settings.json` and `opencode.json`
have different schemas, so they are two files kept in sync by hand.

## Setup on a new machine

```sh
git clone <this-repo> ~/projects/workspace
~/projects/workspace/setup.sh
```

`setup.sh` symlinks `AGENTS.md` (as `~/.claude/CLAUDE.md` and `~/.config/opencode/AGENTS.md`), `settings.json`, `memory/`, each skill in `skills/` and each agent in `agents/` into `~/.claude`,
then generates `opencode-agents/` and symlinks `opencode.json` and those agents into `~/.config/opencode/`.
It's idempotent (safe to re-run) and backs up any existing real files it would
replace. The memory target path is derived from the repo's parent directory.
