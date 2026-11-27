# Agent guide

For AI coding agents. Humans: [README](README.md).

## Project

<!-- One or two lines: what it is, the main parts, where the status lives. -->

## Where things are

| Need | Read |
|---|---|
| Terms | [docs/glossary.md](docs/glossary.md) |
| What's undecided, choices to review | [docs/open-questions.md](docs/open-questions.md) |
<!-- One row per area doc. -->

## Commands

| Command | Does |
|---|---|
<!-- Run, test, typecheck, lint. Say which checks must pass before a task is done. -->

## Conventions

- **Trunk-based:** commit straight to `main` in small, working commits (checks pass). No long-lived or stacked branches.
- **One home per fact.** Each rule lives in the doc of the area that owns its data; others link to it. When a rule changes, change it there.
- **Docs hold only what the code can't show.** Keep a line only if an agent reading the code would get it wrong or "fix" it, or the user must approve changing it; give the reason for rules that look removable. Defaults, limits, screen flows and implementation details belong to the code and tests. No rejected options, no history (git has it). Aim for about 1000 words per doc.
- **Specs are temporary.** A spec written before building is cut to its decisions once the code and tests exist.
- **Choices you make while building** go in code and tests, plus one line under "To review" in `docs/open-questions.md`; not into the area docs.
- **Use the glossary terms** exactly.
- **Don't guess open questions.** If a task depends on one in `docs/open-questions.md`, ask.
- Short and concrete: bullets and tables, no filler.
