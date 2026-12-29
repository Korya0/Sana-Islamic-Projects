# Tasbih enhancements

> **Last reviewed:** 2026-12-19
> **Status:** Stable (screenshots deferred)

## Purpose & Scope
- **Goal:** let users count tasbeeh up to 999,999,999 with compact display of big numbers, give each tasbeeh its own repetition goal while sharing today's count, best day, and streak, move between saved tasbeeh items from the screen, confirm before clearing a counter, start from three name-only free presets led by salawat, and turn on an optional daily reminder notification — all locally, offline, with no account.
- **Out of scope:** focus mode, sharing the count, tap ripple/bump animation, dhikr meanings line and 6-preset gallery, Aref Ruqaa font, educational content, visitor comments, «بناء النور» collective building, six-language switcher, Space shortcut, cloud sync/accounts, in-app welcome-back message, and system notifications for goal completion. Full list with reasons in [`spec.md`](spec.md) Out of Scope and `docs/backlog.md`.
- The existing tasbeeh feature was built inside Adhkar; its current behavior is documented in `docs/modules/features/adhkar/README.md` and `docs/modules/features/adhkar/spec.md` Part 2.

## What is implemented
- Shared compact number formatting with full screen-reader values, and the shared 999,999,999 cap.
- Per-item tasbeeh goals with an item completion dialog, plus shared today/best-day/streak stats that roll over on the local day.
- Previous/next item navigation and a compact stats header; saved-tasbeeh home card.
- Reset confirmation on both the reading and tasbeeh counters.
- Name-only preset chips (salawat first), with a text-style create action and `+` icon below them, that create free-counting items.
- Optional daily tasbih reminder with time choice, permission guidance, and a 2-hour follow-up cancelled when the app opens.

## Docs
- Requirements: [`spec.md`](spec.md) — approved 2026-12-19. P0–P4 are implemented; screenshots are deferred with the other features.
- Exploration and decision history: [`discovery.md`](discovery.md).
- Session handoff: [`status.md`](status.md).
