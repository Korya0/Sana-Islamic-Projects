# Backlog (out of scope, kept for later)

Format: item — verdict — reason — date — source feature/spec.

## From adhkar spec (Gate 1, 2026-12-16)

- AI-generated azkar — Out — no plan for it — 2026-12-16 — `modules/features/adhkar/spec.md` (Out of Scope)
- Saving daily reading progress between sessions — Out — reader counters stay session-only by design — 2026-12-16 — adhkar spec
- Time-based category reordering on the home screen — Out — category places must stay stable (badge highlights without reordering instead) — 2026-12-16 — adhkar spec
- ~~Statistics and streaks — Out — not needed for v1 — 2026-12-16 — adhkar spec~~ → Reopened 2026-12-19 by developer: In for Tasbih (`C-01`/`C-02`, daily goal + today/best-day/streak) — see `modules/features/tasbih/discovery.md`
- Backup/export of custom azkar — Out — cannot be done at this stage — 2026-12-16 — adhkar spec
- Sharing azkar as an image, link, or importable format — Out — not planned for v1 — 2026-12-16 — adhkar spec
- Keeping the screen on while reading — Out — not now — 2026-12-16 — adhkar spec
- Cloud sync and accounts; remote/self-hosted audio or content delivery — Out — no backend decision for v1; adhkar audio is bundled — 2026-12-16 — adhkar spec
- Volume-button counting in the background or while the screen is locked, and on non-Android platforms — Out — Android foreground only by design — 2026-12-16 — adhkar spec
- Search across category titles (C-09) — Later — catalog is still small; revisit if it grows — 2026-12-16 — adhkar discovery/spec
- Android home-screen widget (C-10) — Later — native widget work is ask-first; after the core feature ships — 2026-12-16 — adhkar discovery/spec

## From qibla spec (Stage B, 2026-12-18)

- Display distance to Kaaba (`km`) in the Qibla UI (`C-10`) — Out — keep Qibla UI minimal without distance text — 2026-12-18 — `modules/features/qibla/spec.md`
- Manual city picker or cached last-known location fallback when GPS/permission is unavailable (`C-11`) — Later — deferred past v1; v1 guides user to settings — 2026-12-18 — `modules/features/qibla/spec.md`
- Interactive 3-step Qibla help dialog & header info button (`C-08`) — Out — removed per developer feedback during device verification — 2026-12-18 — `modules/features/qibla/spec.md`

## From names-of-allah spec (Gate 1, 2026-12-19)

- Favorites / Bookmarking (`C-05`) — Out — developer does not want favorites in this feature — 2026-12-19 — `modules/features/names-of-allah/spec.md`
- Audio pronunciation per name (`C-06`) — Out — developer excluded audio for Names of Allah — 2026-12-19 — `modules/features/names-of-allah/spec.md`
- Memorization quiz / flashcards (`C-07`) — Out — developer excluded quiz/flashcards — 2026-12-19 — `modules/features/names-of-allah/spec.md`
- Built-in Tasbih counter per name (`C-08`) — Out — belongs to the dedicated `Tasbih` feature — 2026-12-19 — `modules/features/names-of-allah/spec.md`
- Daily Name notification / home-screen widget (`C-09`) — Out — developer excluded notifications and widget — 2026-12-19 — `modules/features/names-of-allah/spec.md`
- Copy action (`C-04`) — Out — developer removed copy from Names of Allah — 2026-12-19 — `modules/features/names-of-allah/spec.md`

## From tasbih enhancements (Stage B, 2026-12-19)

- In-app welcome-back message (`C-03`) — Out — developer: no internal message needed; the home tasbih card/counters are already in front of the user (replaced by the opt-in reminder notification, `C-16`) — 2026-12-19 — `modules/features/tasbih/discovery.md`
- Focus mode (`C-04`) — Out — developer: no need, the app already has its own minimal screen — 2026-12-19 — `modules/features/tasbih/discovery.md`
- Share count as text / system share sheet (`C-05`) — Out — developer does not want sharing; no new package — 2026-12-19 — tasbih discovery
- Tap ripple + count bump animation (`C-06`) — Out — developer: the app's existing treatment is better — 2026-12-19 — tasbih discovery
- Dhikr meanings line + 6-preset gallery (`C-07`) — Out — developer does not want it — 2026-12-19 — tasbih discovery
- Decorative calligraphy font Aref Ruqaa (`C-08`) — Out — stay on the app's existing fonts — 2026-12-19 — tasbih discovery
- Educational content: salawat virtue, how-to khatmah, FAQ (`C-09`) — Out — developer declined — 2026-12-19 — tasbih discovery
- Visitor comments section (`C-10`) — Out — developer: no comments (would need a backend) — 2026-12-19 — tasbih discovery
- «بناء النور» collective mosque-building counter + donate adhkar (`C-11`) — Out — developer: no collective building (would need a backend, religious/financial review) — 2026-12-19 — tasbih discovery
- Six-language switcher (`C-12`) — Out — Arabic only for v1 — 2026-12-19 — tasbih discovery
- Space keyboard shortcut (`C-13`) — Out — developer: volume buttons already exist in the app; Android only — 2026-12-19 — tasbih discovery
