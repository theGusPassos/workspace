# Agent guide

For AI coding agents. Humans: [README](README.md).

## Project

<!-- One or two lines: what it is, the main parts, where the status lives. -->

## Where things are

| Need | Read |
|---|---|
| Terms | [docs/glossary.md](docs/glossary.md) |
| What's undecided | [docs/open-questions.md](docs/open-questions.md) |
| Look, design tokens | [docs/design.md](docs/design.md) |
<!-- One row per area doc that exists. -->

## Commands

| Command | Does |
|---|---|
<!-- Run, test, typecheck, lint, and `check`: every check, run by the pre-commit hook; must pass before a task is done. -->

## Validate

<!-- How QA sees it running, read by /change and the evaluator: start it with throwaway data (never the live data), drive it, what evidence to show. -->

## Conventions

- **Trunk-based:** commit straight to `main` in small, working commits (checks pass). No long-lived or stacked branches.
- **One home per fact.** Each rule lives in the doc of the area that owns its data; others link to it. When a rule changes, change it there.
- **Docs hold only what the code can't show.** Keep a line only if an agent reading the code would get it wrong or "fix" it, or the user must approve changing it; give the reason for rules that look removable. Defaults, limits, screen flows and implementation details belong to the code and tests. No rejected options, no history (git has it). Aim for about 1000 words per doc.
- **Specs are temporary.** A spec written before building is cut to its decisions once the code and tests exist.
- **Choices you make while building** go in code and tests, not into the docs. When a choice is the user's to make, ask them; don't write it into `docs/open-questions.md` unless they ask.
- **Use the glossary terms** exactly.
- **Rules go in checks first.** When a test, lint, type or hook can enforce a rule the user decides, add it in the same commit instead of writing the rule down.
- **Don't guess open questions.** If a task depends on one in `docs/open-questions.md`, ask.
- **Few, short comments.** Only a non-obvious why, or a link to the rule's doc. No restating the code, no history.
- Short and concrete: bullets and tables, no filler.
