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
- `AppPrevNextBar` delete-or-reuse decision — Later — no callers after the names detail screen was deleted (2026-12-29); kept in core in case adhkar navigation reuses it — 2026-12-29 — `modules/features/names-of-allah/status.md`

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

## From adhkar duplication audit (2026-12-20, `refactor` branch — implemented in one pass)

> Implemented 2026-12-20 on `refactor` (developer-requested; the screen-shell item was
> excluded by the developer). The bullets below are the record of what was unified.

- Shared adhkar menu/action tile (4 private copies) + prev/next bar (2) + home section-header ⋯ trailing via core `AppIconButton` (2 hand-rolled) + reminder time row (2) + reminder remove row (same file ×2) + switch row (2) + vertical divider (3) — Later — identical/near-identical widget copies across sheets and views — 2026-12-20 — adhkar duplication audit
- `AppDialog.showConfirm` + discard-changes helper in core overlays (confirm/discard `AppDialog.show` rewritten per place; discard dialog in 4–6 places) — Later — same two-button wiring repeated — 2026-12-20 — adhkar duplication audit
- Failure→toast helper in core `AppToast` (17 `FailureResult`→`AppToast.show` sites; router `_showActionError` covers only 3 of 9) — Later — identical idiom per call site — 2026-12-20 — adhkar duplication audit
- `AdhkarSettingsSheet.show` opener (4 copies: reader, tasbeeh view, router ×2) + unified tasbeeh-reminder opener (view + router + permission gate in `_toggle`) + router push-then-reload helper + move tasbeeh dispatch to router callbacks — Later — same sheet-open/save flows re-implemented per surface — 2026-12-20 — adhkar duplication audit
- Volume-cover helper `withVolumeCovered` (8 push/pop sites; tasbeeh view pops without try/finally in 2 sites) + ReaderCubit refcount parity + shared volume-sync guard (drop duplicated `MissingPluginException` catches already in channel service) — Later — identical skeleton, inconsistent safety — 2026-12-20 — adhkar duplication audit
- Notification-permission plumbing shared between `ReminderCubit`/`TasbeehReminderCubit` (flags fetch/requests + state fields) and merge `syncOnOpen`/`onResume` bodies — Later — near-identical permission logic; scheduling stays separate — 2026-12-20 — adhkar duplication audit
- `CustomAzkarData` entity helpers (`copyWith`/`withoutCustomCategory`/`withoutBuiltInEdit`) — delete/restore payload rebuilt in 3 cubits — Later — missing entity operations force copy-paste — 2026-12-20 — adhkar duplication audit
- Generic single-value JSON repository for the 6 identical single-key repositories + tolerant JSON parse helpers for persisted models (resolve `reminder_model` int-only vs num divergence at fix time) — Later — read/write + parse guards copied per model — 2026-12-20 — adhkar duplication audit
- Unified Arabic field rule (letters+cap+duplicate) with cap parameter over shared `ArabicText` primitives (3 implementations; caps 50/500 stay) — Later — same triple rule three times — 2026-12-20 — adhkar duplication audit
- Minor intra-file/small helpers: TasbeehCubit rolled-emit guard ×4, `byId`/title/existing-names/next-id lookups, domain list-equality, first-incomplete scan, day-key validity + minutes getters, stats-card hoist — Later — small repeated helpers — 2026-12-20 — adhkar duplication audit
- Optional/low-priority: bordered-container decoration (5 sites), `AppStateContent.error` factory (3 sites), screen shell (4 views), permission-content arg pass-through (3 sites) — Later — repetition tolerated unless touched anyway — 2026-12-20 — adhkar duplication audit

## From adhkar Azkary content change (2026-12-30)

- Tib (الطب النبوي) content and screen from the Azkary library — Out — developer: the asset was deleted and is not part of the app — 2026-12-30 — `modules/features/adhkar/spec-azkary.md`
- Adhkar `source` (references) field — Out — developer does not want it displayed or kept — 2026-12-30 — `modules/features/adhkar/spec-azkary.md`
- Adhkar `virtue` (فضل الذكر) field — Out — developer does not want it displayed or kept — 2026-12-30 — `modules/features/adhkar/spec-azkary.md`
- Splitting adhkar/categories files or lazy-loading the main adhkar content — Out — data is small; no benefit — 2026-12-30 — `modules/features/adhkar/spec-azkary.md`
- Comparing the Azkary content with the old 5 categories text-by-text — Out — old content is not kept — 2026-12-30 — `modules/features/adhkar/spec-azkary.md`
- Favorites feature beyond pinning — Out — developer does not want favorites — 2026-12-30 — `modules/features/adhkar/spec-azkary.md`
