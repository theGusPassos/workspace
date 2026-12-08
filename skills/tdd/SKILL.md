---
name: tdd
description: Test-driven development, one red → green → refactor slice at a time, tests only at agreed seams. Use when building a feature or fixing a bug test-first, when the user mentions TDD, red-green or "write the test first", or when implementation.md lists seams to test.
---

# TDD

Build behavior one vertical slice at a time: one failing test, the least code to pass it, then tidy. Tests worth keeping check behavior through a public interface, so they survive refactors.

## 1. Before the first test

- **Runner:** find how the project runs one test file and the full check (AGENTS.md / CLAUDE.md, package scripts). No test setup → ask before adding one.
- **Seams:** a seam is the public boundary a test calls (a function, an endpoint, a CLI) without reaching inside. Test only at agreed seams.
  - Listed in `implementation.md` or the conversation → use those.
  - Otherwise propose them, one line each: what it catches, what it misses. Wait for the user's OK. As a subagent you can't ask: stop and reply with the proposal.
- **Words:** if `GLOSSARY.md` exists, name tests and interfaces with its terms.
- **Bug fix:** the first test reproduces the user's exact symptom at a seam that reaches it. If no seam can, say so; that's a design finding, not a reason to test somewhere shallower.

## 2. The loop, per slice

1. **Red.** Write one test for one behavior. Run it alone. It must fail on the assertion, for the reason you expect. A failure from an import error, typo or missing setup isn't red yet: fix that and re-run.
2. **Green.** Write only enough code to pass it. No code for tests you haven't written. Run it, then the other tests in that file.
3. **Refactor.** Only with everything green: remove duplication, rename, simplify. Change no behavior; re-run after each change. Nothing to tidy → skip.

Next slice: pick the behavior the last slice taught you is most important, not the next item from a list written up front.

## 3. Done

Run the full check command and show the result. Every seam tested, or a reason written in your reply why not.

## Good tests

- Call the seam, assert what a caller sees. Name says *what* ("member can book a free slot"), not *how*.
- Expected values come from an independent source: a literal, a worked example, the spec. `expect(total(items)).toBe(items.reduce(...))` passes by construction; `toBe(15)` doesn't.
- Verify through the interface, not a side door: after `createUser`, call `getUser`, don't query the table.
- One behavior per test. A failing test should name what broke.

## Mocks

Only at system boundaries you don't control: external APIs, email, payments, time, randomness. Prefer a real test DB or temp dir over mocking them. Never mock your own modules.

To make a boundary mockable, pass it in (`charge(order, paymentClient)`, not `new Stripe()` inside) and give it one function per operation (`api.getUser`, `api.createOrder`), not one generic `fetch` the mock has to branch on.

## Smells: stop and rethink

- The test breaks when you refactor without changing behavior → coupled to internals.
- Asserts on call counts, call order or private state.
- Many tests written before any code passes (horizontal slicing): they test an imagined shape.
- Setup longer than the test → the seam is in the wrong place or the module does too much.

## When not to

Layout, styling, config, one-line glue, throwaway spikes: build them directly and verify by running. Say you skipped TDD and why.
