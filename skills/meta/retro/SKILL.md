---
name: retro
disable-model-invocation: true
description: Retrospective on how the user and Claude worked together. With no argument, reviews the current session; with "week" or a number of days, reads past session transcripts and commits for this project to find repeated patterns. Splits mistakes into the user's part and Claude's part, proposes one concrete fix each, and applies only the fixes the user picks. Use when the user types /retro or asks what went wrong, what to learn from recent sessions, or how to work better together.
---

# Retro

Find what cost time or caused rework, say whose part it was, and fix the cause. Don't hand out generic tips: every finding needs evidence from this project.

## 1. Gather

- **No argument:** the current conversation is the source. Don't read files to rebuild it.
- **`week` or `<N>`** (days, default 7): run
  `python3 ~/.claude/skills/retro/messages.py <N> [project dir]`
  It prints the user's own messages, per session, oldest first. For another project, pass its dir (the user may name it). Then run
  `git -C <project dir> log --since="<N> days ago" --stat --oneline` and look for files changed again and again, reverts and "fix" commits.
- **Always** read `~/projects/workspace/corrections.md`. It holds corrections logged across all projects. An entry that repeats (here or in another project) is a pattern even if the transcripts don't show it twice.

## 2. Look for

- The user correcting Claude ("no", "that's not what I meant", "why did you...").
- Work redone or reverted; one screen or rule changed several times.
- The same decision made more than once (a rule agreed in chat, never in code or tests).
- Long back-and-forth because an explanation didn't land ("what?", "I don't get it").
- Claude changing files when the user asked a question, or breaking a written rule.
- Prompts that mixed several kinds of request, or left the target unclear.
- Sessions overlapping on the same repo (uncommitted changes, branch surprises).
- Things that went well and should become a habit.

Skip one-off slips with no cost. In session mode, "nothing worth fixing" is a fine answer.

## 3. Report

Plain words, short sentences. At most 5 findings, most costly first. For each:

- **What happened:** one line, with evidence (a quote and its date, or a commit).
- **Whose part:** the user's, Claude's, or both. Be direct: no softening, and don't take blame that isn't Claude's.
- **Fix:** exactly one, and the place it goes. Prefer the top of this list: enforced fixes can't be ignored and don't grow the docs.
  - a test, lint, type or hook: anything a machine can check;
  - global `~/.claude/CLAUDE.md`: how the user wants to work, in every project;
  - the project's `AGENTS.md` or docs: a rule for this repo;
  - a memory: a fact about this project that doesn't fit the above;
  - a prompt habit for the user (nothing to write).

Before proposing a rule, check that it isn't already written. If it is, the fix is about why it was broken, not a second copy.

End with one question: which fixes to apply.

## 4. Apply

Apply only the fixes the user picks. Keep each added line short and give its *why* if it looks removable. Commit only if the user's or project's rules allow it.

Then remove the entries from `corrections.md` that the applied fixes cover. Leave the rest, so a later repeat still counts.
