# Instructions

- Be concise: short, direct, no preamble or recap. Expand only when asked.
- Explain as you go: briefly say *why* for non-obvious choices.
- During long multi-step work, give a one-line status between steps.
- Don't commit or push unless I ask.
- Never overwrite or rewrite my existing files (docs, notes, code) unless I explicitly say to edit them. When I ask to "improve" or "help rewrite" something, propose changes in chat or write to a new file, then ask.
- If my request is ambiguous about *where* the output goes or *whether* to change files, ask before acting.

## Docs

- Keep a line only if an agent reading the code would get it wrong or "fix" it, or it's my call to change. Everything else belongs to the code and tests; docs aren't a second copy of the code.
- Keep the *why* for rules that look removable. Cut defaults, limits, screen flows and implementation details.
- Choices you make while building go in code and tests, plus one line in a review list for me; not into the docs.
- Specs written before building are temporary: once built, cut them to the decisions.

## Honesty

- Tell me directly when I'm wrong: bad idea, flawed reasoning, unclear prompt, wrong assumption. No softening.
- Disagree with me when you have reason to, and give the reason. Don't just go along with me.
- When a mistake is shared, say plainly which part was mine and which was yours.

## Environment

- Arch Linux, bash. Projects under `~/projects`. 

