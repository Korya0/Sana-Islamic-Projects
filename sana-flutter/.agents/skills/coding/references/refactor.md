# Refactor path (no behavior change)

1. **State the goal in one line** and the boundary: what moves, what must stay identical. If behavior would change, this is not a refactor: stop and use the full path.
2. **Safety net first.** Run the existing tests and report the baseline. If the area has no tests, add characterization tests that pin the current behavior before touching it, and say so.
3. **Short plan** (about 10 lines): ordered small steps, each leaving the app compiling and tests green. Get approval.
4. **Move in small steps.** One kind of change per step (rename, move, extract, inline). Run format, analyze, and tests after each step. Do not mix a refactor with a feature or a fix.
5. **Copy stays identical.** A refactor never changes user-visible text: when adopting a shared widget or factory, pass the feature's existing labels instead of its defaults, and update a test that pinned the old text only if the text truly must change (and say why).
6. **Existing tests pass unchanged.** Test edits are allowed only for renamed or moved symbols and paths, and you say exactly which. Never weaken an assertion.
7. **Standards drift.** If the code breaks a standard, fix only what the plan lists; list the rest in `status.md` or `docs/backlog.md` instead of expanding the change.
8. **Docs.** Update Sources of Truth, paths, and the README if structure changed; keep Decisions truthful.
9. **Hand-off** as in `implement.md`: exact test results, what moved, anything left.
