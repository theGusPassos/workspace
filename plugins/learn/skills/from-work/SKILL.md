---
name: from-work
disable-model-invocation: true
description: Turn a concept the user ran into at their job (e.g. "linkerd") into a study plan that builds up the prerequisites in order, saved in the plan tracker (~/selfhost/plan-tracker). Use when the user brings a tool, system or idea from work and wants to learn it from the ground up, or types /learn:from-work <concept>.
---

# From work

One concept from work becomes one plan. Its phases are the prerequisites, in the order they must be learned, ending with the concept itself.

## Steps

1. **Find what the user already knows.** Read `~/selfhost/plan-tracker/data/plans/*.json` (or under `$PLAN_TRACKER`): items with `"done": true` are known ground. Add anything the conversation says about their level.
2. **Map the prerequisites.** List what the concept stands on, then what those stand on, and stop at things the user already knows. For linkerd that might run: containers → Kubernetes networking → service mesh ideas → mTLS → linkerd. Cut anything not needed to understand the concept at work; this is a path to one target, not a survey of the field.
3. **Ask one question only if it changes the path:** usually how deep they need to go (use it at work vs. run or debug it). Otherwise assume "use it at work and debug it when it breaks" and say so in the description.
4. **Write the markdown** to a file in the scratchpad, in the plan skill's format (`${CLAUDE_PLUGIN_ROOT}/skills/plan/SKILL.md`, Format and Rules sections). Then:
   - Title: `<Concept> (from work)`, so job-sourced plans stand apart in the tracker, which has no tags.
   - Description: start with `From work:` and one line on where the concept shows up in the job, if known.
   - One phase per prerequisite, in learning order; the last phase is the concept itself. Each phase gets a one-line description of why it's needed for the next.
5. **Save:** `node ${CLAUDE_PLUGIN_ROOT}/scripts/save-plan.mjs <file.md>`.
6. **Reply** with the title, saved path, and the path as one line (`A → B → C → concept`). Name any prerequisite you skipped because it's already done.
