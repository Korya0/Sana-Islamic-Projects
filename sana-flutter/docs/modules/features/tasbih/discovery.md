# Discovery: Tasbih enhancements (borrowing from salawatcounter.com)

> **Date:** 2026-12-19
> **Mode:** Explore
> **Stage:** C Specify — spec approved by the developer on 2026-12-19 (Gate 1); hand-off docs (`status.md`, feature README stub, `docs/modules/README.md`) created. Planning and coding not started.

Working document. After the spec is approved, `spec.md` is the source of truth; this stays as history.

## Inputs

- Developer-supplied reference page: `https://salawatcounter.com/arabic.html` — full HTML/CSS/JS pasted in the session on 2026-12-19 (source for every "site" claim below).
- Existing implementation: `lib/features/adhkar/**/tasbeeh*` (Tasbeeh lives inside the Adhkar feature today; decision: keep it there for this scope).
- Existing docs: `docs/modules/features/adhkar/spec.md` Part 2 (Tasbeeh), `docs/backlog.md`, `docs/decisions.md`, `.agents/standards/project.md`.
- Developer verdicts given 2026-12-19 (Arabic chat, recorded below).
- Comparable apps (quick scan, 2026-12-19): Tesbih: Tasbeeh Dhikr Counter (Google Play — daily goal, streak, today/weekly/all-time stats), Tasbih Counter – Daily Dhikr (App Store — offline, goals), Zikra (daily goal, streak, weekly chart), CountUp (focus mode, goals, 30-day stats), Tasbiah.com (goal, auto-save, volume-button counting).

## What the app already has (no gap)

- Tap counter + decrement + reset, independent counter per saved item, persisted locally (Hive), survives restarts.
- Preset chips (سبحان الله، أستغفر الله، الحمد لله with 33 beneath), custom tasbeeh create/edit/delete, optional target, target-cycle restart, free cap 9999, gauge wrap at 1000.
- Haptics, Android volume-button counting, shared font-size setting, three-dot shared settings sheet, 33-dot ring gauge, Arabic RTL.
- Global light/dark theme.

## Constraints

| Constraint | Rules out | Requires |
|---|---|---|
| No backend for v1 (decision deferred, `decisions.md` 2026-12-14) | Accounts, cross-device sync, remote content updates, comments, collective counters | All new data local in Hive; stats are per-device |
| Arabic only, RTL, v1 (`decisions.md` 2026-12-14) | Language switcher / 6 locales offered by the site | Every new string through gen-l10n; mirrored geometry |
| Android only shipped (`project.md`) | Web/desktop keyboard `Space` shortcut as a primary interaction | Touch + Android volume buttons stay the count inputs |
| Offline-first local storage | Cloud backup of stats; stats do not follow a new device | Local date rollover logic; document that stats are per-device |
| Existing design system (`ui.md`, tokens, `AppTextStyles`, fonts Cairo + AmiriQuran) | Copying the site's CSS/neumorphism, new fonts | Re-style every borrowed idea with Sana tokens/theme |
| Approved Adhkar spec Part 2 (Tasbeeh) | Silent behavior changes | Any change to reset/target/counter behavior must be edited visibly in the spec |
| Earlier backlog item "Statistics and streaks — Out" (2026-12-16) | Adding stats without a decision | Reopened by the developer on 2026-12-19 (see below) |
| No new dependency without approval (`AGENTS.md`) | Adding `share_plus` | Not needed — share was rejected |

## Candidate features

Site-only ideas mapped against the app. Verdicts decided by the developer on 2026-12-19.

| ID | Feature (site source) | Category | Why | Effort | Depends on | Verdict | Reason (developer, 2026-12-19) |
|---|---|---|---|---|---|---|---|
| C-01 | Daily goal («هدف اليوم»): editable target, progress bar + ring, in-app completion dialog + new round | Differentiator | Turns counting into a daily habit; site's most prominent feature | M | — | **In** | Approved; reopens the earlier Out decision. Goal is global across all tasbeeh items. In-app feedback only (no notification). On reaching the goal: congratulation dialog → counter resets and a new round starts; this reset does not reduce today's count |
| C-02 | Stats row: اليوم / أفضل يوم / أيام متتالية (streak), day rollover at midnight | Expected | Comparable apps all show goal + streak; drives consistency | M | C-01 (shares daily counter) | **In** | Approved; earlier backlog Out item reopened |
| C-03 | Welcome-back summary («أهلًا بعودتك — أحصيت X ذكرًا») on opening the tasbeeh screen | Nice-to-have | Cheap encouragement, uses total already computed | S | — | **Out** | Developer 2026-12-19: no in-app message needed — the home tasbih card/counters are already in front of the user; replaced by the optional reminder notification (C-16) |
| C-04 | Focus mode: hide header/stats/cards, keep only the counter | Expected | Long counting sessions | S | — | **Out** | Developer: no need — the app already has its own minimal screen |
| C-05 | Share count as text via system share sheet | Expected | Dawah/encouragement | S | Package `share_plus` | **Out** | Developer: does not want sharing; no package |
| C-06 | Tap ripple + count bump animation | Nice-to-have | Tactile visual feedback | S | — | **Out** | Developer: the app's existing treatment is better |
| C-07 | Dhikr meanings line + 6-preset gallery | Nice-to-have | Meaning adds understanding | S | — | **Out** | Developer: not wanted |
| C-08 | Decorative calligraphy heading using Aref Ruqaa | Nice-to-have | Site's hero font | S | New font asset + `pubspec.yaml` edit | **Out** | Developer: stick to the app's existing fonts |
| C-09 | Educational content: فضل الصلاة على النبي، آثارها، طريقة الختمة، FAQ | Differentiator | Site's SEO value | M | Content verification | **Out** | Developer declined |
| C-10 | Comments section (visitor reviews) | Nice-to-have | Engagement | L | Backend + moderation | **Out** | Developer: will not do comments |
| C-11 | «بناء النور» collective building counter + donate adhkar | Differentiator | Social motivation | L | Backend, religious/financial review | **Out** | Developer: will not do collective building |
| C-12 | Six-language switcher | — | Site parity | L | Shipped locales | **Out** | Arabic only for v1 |
| C-13 | `Space` keyboard shortcut | Nice-to-have | Web/desktop only | S | Web/desktop platform | **Out** | Developer: volume buttons already exist in the app |
| C-14 | Confirmation dialog before reset | — | Safety on big counts; site uses `confirm()` | S | Spec Part 2 edit | **In** | Developer approved: add reset confirmation dialog to **both** the Adhkar reading screen and the Tasbih screen |
| C-16 | Opt-in daily tasbih reminder notification (replaces the dropped in-app welcome-back) | Differentiator | Retention; reuses the existing notifications stack (`flutter_local_notifications`, shared `NotificationService`, adhkar reminder permission/exact-alarm flow) — no new package | M | Notifications settings + shared permission flow | **In** | Developer 2026-12-19: switch in tasbih settings (off by default until permission); auto-enables on opening the tasbih screen once notification permission is granted (from adhkar reminders or the tasbih sheet) with no extra setup steps — a manual switch-off stays off; turning on without permission shows the same permission bottom sheet as adhkar reminders, otherwise schedules automatically (no weekday picker); daily at a user-chosen time (default 12:00 noon; no time → noon) even if today's goal is reached; one follow-up ~2h later the same day only if the user did not open the app; taps open the tasbih screen whether app is open, background, or closed; generic wording with approved copy (first «لسه مكمّلتش ورد التسبيح النهارده — كمّل سبحتك»، follow-up «وردك مش هياخد ٣ دقايق — كمّل سبحتك») and never names a specific dhikr; reschedule after reboot |
| C-15 | Presets: all 3 choices show the name only (no «33» beneath); preset items are created free (no target → run to the feature max 9999) and stay editable. «سبحان الله» is replaced by the salawat preset | Expected | Developer request 2026-12-19: the three ready presets become الصلاة على النبي / أستغفر الله / الحمد لله, free by default | S | l10n + preset list + remove preset target | **In** | Developer 2026-12-19 (second round): name only without 33; default free with the max allowed number as the end; user can edit freely as before. The 2026-12-29 UI refinement uses separate bordered preset chips beside each other, with a text-style «إنشاء سبحة» action and `+` icon below |

## Implications

- C-01/C-02: requires a global daily counter + per-day history (last date, daily count, best day, streak) stored in the Tasbih store; `SavedTasbeeh` shape change is a schema change — **approved by developer 2026-12-19**. Data is per-device, no backup possible without backend. Must handle date rollover while the app stays open and timezone/clock changes (site re-checks every 60 s).
- C-01/C-02 (developer follow-up, second round 2026-12-19): reaching the daily goal shows a congratulation dialog telling the user they will start a new round; the counter resets and a new round begins. That reset is "start of a new round", not an undo — it must NOT reduce today's count/home stats (the manual reset rule "reset does not reduce today's count" applies here too). Round progress restarts at 0 toward the same goal; goal completions repeat each round. Exact round semantics to confirm (see Open Asks).
- C-01: goal is global across all tasbeeh items (approved default). Which taps count toward today: every increment on any tasbeeh item; decrement reduces today's count (not below 0); reset (manual or new-round) does not reduce today's count (developer agreed 2026-12-19).
- C-02: numbers/dates must go through l10n; verify how counters currently render digits (Arabic-Indic) before spec (unverified).
- C-03: dropped (Out) 2026-12-19 — no in-app welcome-back message; the home tasbih card is already in front of the user.
- C-16: local notification only, reusing `flutter_local_notifications` + the shared `NotificationService` and the adhkar reminder permission/exact-alarm bottom sheet (no duplicated permission logic, no new package). Reminder switch in tasbih settings, off by default until notification permission exists; permission bottom sheet only appears when the user tries to enable without permission. Auto-enable (developer 2026-12-19): with permission already granted (from adhkar reminders or the tasbih sheet), opening the tasbih screen turns the reminder on at the saved time with no extra setup steps (a manual switch-off stays off). Scheduling: daily at chosen time (default 12:00 noon), no weekday picker, even if today's goal was reached; one follow-up 2 hours later the same day only if the user did not open the app; tapping opens the tasbih screen (cold/warm/background); wording is generic tasbih wird (first «لسه مكمّلتش ورد التسبيح النهارده — كمّل سبحتك»، follow-up «وردك مش هياخد ٣ دقايق — كمّل سبحتك»; never names salawat or any specific dhikr); reschedules after reboot like adhkar reminders; turning the switch off cancels pending reminders.
- C-14: applies to both the Adhkar reading counter bar and the Tasbih counter bar. Overrides Adhkar spec Part 2 ("decrement and reset need no confirmation and open no menu or dialog") — that spec line will be edited visibly in Stage C.
- C-15: preset chips show the name only (the old «33» line under each chip is removed) and preset items are created with **no target** (free counting runs to the feature max, `AdhkarLimits.countCap = 9999`); the user can still edit the target later like any item. `AdhkarLimits.tasbeehPresetTarget = 33` becomes unused for presets. Existing saved items keep their own targets (no migration). Adhkar spec Part 2 ("three preset chips … each with 33 beneath it") will be edited visibly in Stage C. Wording of the salawat preset text still to confirm (default «اللهم صلِّ على محمد»).

## Conflicts resolved

| Conflict | Alternatives (trade-offs) | Recommended | Decision (2026-12-19) |
|---|---|---|---|
| Daily goal + stats (C-01/C-02) vs backlog "Statistics and streaks — Out" (2026-12-16) | (a) Keep Out; (b) Reopen and add goal + full stats now; (c) Add daily goal only, stats Later | (b) | **Reopened → In (b)**: goal + 3-stat row |
| Comments + بناء النور (C-10/C-11) vs no backend for v1 | (a) Build backend now; (b) Keep local-only, drop both; (c) Move both to Later until a backend decision | (c) | **Out** — developer will not build them (not Later) |
| Site reset confirmation (C-14) vs Adhkar spec "reset needs no confirmation" | (a) Keep spec behavior; (b) Add confirmation and edit spec | (a) | **In (b)** — reset asks before clearing in both reading and tasbeeh screens |
| Share (C-05) needs a new package | (a) Approve `share_plus`; (b) Copy-to-clipboard only; (c) Skip | (a) | **Out** — no sharing, no new package |
| Site multi-language vs Arabic-only v1 | (a) Arabic only; (b) add locales | (a) | **Out** — Arabic only for v1 |

## Platform differences

| Topic | Android | iOS | Web / Desktop | Choice (same / degrade / specific) |
|---|---|---|---|---|
| Counting input | Tap + volume buttons (app) | Not shipped | — | Same as today |
| Focus mode / ripple | — | — | — | Out (not needed) |
| Share | — | — | — | Out |
| Keyboard `Space` (site) | Not a primary input | — | Local debug only | Out |
| Stats local persistence | Hive on device, no sync | — | — | Same; documented as per-device |
| Goal completion feedback | In-app dialog only | — | — | Same; no system notification for completion. The separate opt-in daily tasbih reminder uses local notifications (C-16) |

## Content, legal, privacy

- No new religious content is added (C-09/C-11 Out). Existing religious content reviewer: **محمود محمد** (developer confirmed 2026-12-19).
- C-15 reuses the salawat wording already used in the app (verify string; reviewer محمود محمد).
- No comments, no data collection, no analytics added. All new data (daily goal, today/best/streak) stays in local Hive storage.

## Gap check

| # | Finding | Class (Blocker / Ask / Assume / Note) | Proposed default | Resolution |
|---|---|---|---|---|
| 1 | Feature home: Tasbih lives under `lib/features/adhkar` and Adhkar spec Part 2; V1 scope lists Tasbih separately | Ask | Keep implementation in Adhkar; this spec is `docs/modules/features/tasbih/spec.md` and references Adhkar Part 2 | Accepted default (no comment from developer → approved) |
| 2 | Daily goal scope: global across all tasbeeh items vs per item | Ask | Global (matches site + comparable apps) | Resolved: Global |
| 3 | Stats: full 3-stat row vs goal only | Ask | Full row (اليوم / أفضل يوم / أيام متتالية) | Resolved: full row |
| 4 | `share_plus` dependency approval | Ask | — | Resolved: Out, not needed |
| 5 | Where borrowed UI goes: tasbeeh screen and/or home tasbeeh card | Assume | Tasbeeh screen; home saved card shows today's goal mini-progress | Accepted default (assumption noted in spec) |
| 6 | Arabic-Indic digits on counters | Note | Verify in code before spec; use l10n formatting | Open — check in Stage C |
| 7 | Schema change to `SavedTasbeeh` (add daily stats fields) | Ask | Approve schema change; migrate existing stored data with defaults | Resolved: approved by developer 2026-12-19 |
| 8 | Which feature owns C-09 educational content | Ask | — | Resolved: Out (declined) |
| 9 | C-03 meaning: in-app message vs system notification | Ask | — | Resolved 2026-12-19: C-03 dropped (Out); reminder handled as C-16 notification |
| 10 | A1 — preset wording for the salawat preset (C-15): «اللهم صلِّ على محمد» vs «الصلاة على النبي» | Ask | «اللهم صلِّ على محمد» (shown as the chip text with no 33 beneath) | Resolved 2026-12-19: developer agreed on «اللهم صلِّ على محمد» |
| 11 | A2 — what counts toward today's goal | Ask | Every increment on any tasbeeh item counts; decrement reduces today's count not below 0; reset does not reduce today's count | Resolved 2026-12-19: developer agreed |
| 12 | A3 — daily goal default and editable range | Ask | Default 100 (agreed); range follows the shared cap | Resolved 2026-12-19: default 100, editable 1..999,999,999 (same shared cap as #19) |
| 13 | C-14 reset confirmation scope: reset only, or decrement too? | Assume | Reset only (decrement stays immediate) | Accepted default |
| 14 | C-14 confirmation wording/buttons | Note | New l10n strings written in Stage C (e.g. "تصفير العداد؟" / "تصفير" / "إلغاء") | To write in Stage C |
| 15 | C-15 presets: chips show name only without 33; presets created free (no target, runs to 9999) and editable later | Ask | Applied to all three presets; existing saved items keep their targets | Resolved 2026-12-19 (developer) |
| 16 | C-01 new round after reaching the daily goal: what resets and how progress restarts | Ask | Congrats dialog → active tasbeeh counter resets to 0, round progress restarts toward the same goal, today's count (home/stats) is NOT reduced and keeps accumulating; each completed round shows the dialog again | Resolved 2026-12-19: developer confirmed |
| 17 | C-01: does the congrats dialog appear every time the goal is reached (each round)? | Ask | Yes, once per completed round | Resolved 2026-12-19: developer confirmed |
| 18 | C-01: dialog actions (single «جولة جديدة» action vs also dismiss) | Ask | One primary action «جولة جديدة» that performs the reset + starts the round; the dialog's header close icon (X) also dismisses it, and counting continues above the goal when it is closed | Resolved 2026-12-19: developer confirmed; taps after the goal are never blocked and may exceed the goal |
| 19 | Developer proposal (2026-12-19): make the count/target number free in Adhkar + Tasbih instead of the 9999 cap | Ask | Replace `AdhkarLimits.countCap = 9999` with one shared cap 999,999,999 (9 digits) shared by reading targets, tasbeeh targets/counts and the daily goal; update asserts, validators, form maxLength, model clamps, l10n message; compact number display inside rings with full number in a11y label; keep Hive/JSON number storage unchanged | **Resolved 2026-12-19: developer agreed** to 999,999,999 shared cap + compact display + full a11y number + dynamic error message |
| 20 | Daily goal editable max (A3) | Ask | Same shared 999,999,999 cap (1..999,999,999), default 100 | Resolved 2026-12-19: agreed |
| 21 | Shared widget for big numbers (`core/widgets/`): compact Arabic format (١٢٫٣ ألف / ١٫٢ مليون / ١٫٢ مليار) with the full number in the Semantics label | Ask | New shared widget `AppNumberText` in `core/widgets/` used by counter rings, dot ring, goal meta and stats; developer suggested a shared core widget | Developer endorsed a shared core widget 2026-12-19 |
| 22 | Tests referencing the old 9999 cap (7 files, ~18 references: `custom_azkar_model_test`, `tasbeeh_models_test`, `tasbeeh_item_test`, `tasbeeh_validators_test`, `reader_cubit_test`, `zikr_form_view_test`, `tasbeeh_form_sheet_test`) | Ask | Update only the limit expectations to the new shared constant so the suite stays green (not weakening/skipping tests) | Resolved 2026-12-19: developer approved («موافق عدل اي مكان براحتك»); codified in tasbih spec Quality assurance |

## Developer amendments, round 3 (2026-12-19)

- **Reading screen above-target counting:** in the adhkar reading screen the automatic move to the next incomplete zikr stays; when the user returns to a completed zikr and taps its counter, the count keeps increasing above the target instead of being blocked. Recorded in `tasbih/spec.md` Part 1 and visibly amended in `adhkar/spec.md` Part 1 (Reading screen).
- **Reminder notification (C-16):** developer decided to drop the in-app welcome-back (C-03) and add an opt-in daily local reminder notification (C-16): switch in tasbih settings, reusing the adhkar reminder permission bottom sheet; automatic daily scheduling at a user-chosen time (default 12:00 noon), no weekday picker; one follow-up later only if the user did not open the app; tap opens the tasbih screen (open/background/closed); generic tasbih wording (no specific dhikr); reschedule after reboot. *(Follow-up interval and copy, and the default-off behavior, were refined in round 4 below.)*

## Developer amendments, round 4 (2026-12-19, final approval)

- **Reminder auto-enable:** the «تذكير يومي» switch is off by default, but once notification permission is granted (whether from adhkar reminders or from the tasbih permission sheet) and the user opens the tasbih screen, it turns on automatically at the default/saved time (12:00 noon) — no extra setup steps. A manual switch-off stays off.
- **Follow-up interval:** shortened from 4 hours to **2 hours** after the first reminder (same day only, still skipped if it would cross midnight).
- **Follow-up copy:** changed to convey that the wird takes only a few minutes — «وردك مش هياخد ٣ دقايق — كمّل سبحتك».
- **First reminder copy (approved):** «لسه مكمّلتش ورد التسبيح النهارده — كمّل سبحتك».
- **All remaining assumptions confirmed** by the developer («اتفق علي كل شي»), including: daily send even if today's goal is reached, follow-up cancelled when the app is opened before its time, switch/time row placement in the tasbih settings sheet, and all earlier spec assumptions.
- **Spec approved 2026-12-19** — `tasbih/spec.md` (55 requirements in 7 Parts; all Open Questions closed); hand-off docs created (`status.md`, feature README stub, `docs/modules/README.md` row).

## Open Asks (all resolved 2026-12-19)

- **A1 (C-15):** resolved — preset text «اللهم صلِّ على محمد» (no 33).
- **B1/B2 (new round):** resolved — confirmed by developer 2026-12-19.
- **A3 / #19–20 (free numbers):** resolved — shared cap `999,999,999` (9 digits) for reading targets, tasbeeh targets/counts and the daily goal; compact ring display + full a11y number; dynamic error message; shared core widget for the compact number.
- **#18:** resolved — dialog has one primary «جولة جديدة» action plus the header close icon (X); taps after the goal are never blocked and counting may exceed the goal.
- **#22 (tests):** resolved — developer approved updating the old-limit expectations (no test removed, skipped, or weakened).
- **C-16 details (rounds 3–4):** resolved — see round 4 above; all spec assumptions confirmed.
- **Stage C:** `docs/modules/features/tasbih/spec.md` approved 2026-12-19 (Status stays Draft until implementation starts); Adhkar spec lines visibly amended for presets, cap, reset confirmation, reading above-target counting, and reopened stats.

## Final scope summary

- **In:** C-01 daily goal + new round after completion, C-02 stats row (today / best day / streak), C-14 reset confirmation in reading + tasbeeh screens, C-15 presets name-only (no 33), free by default to the max, editable; salawat replaces «سبحان الله»; C-16 opt-in daily reminder notification.
- **Out:** C-03 (welcome-back in-app message), C-04, C-05, C-06, C-07, C-08, C-09, C-10, C-11, C-12, C-13.
- **Backlog updated:** reopened "Statistics and streaks"; all Out items appended with reasons.
- **Decisions updated:** daily goal + stats local Hive + schema approved; reset confirmation in both counters; no share package; opt-in tasbih reminder reusing shared notification flow.
- **Spec edits to Adhkar (visible):** presets no longer show 33 and are free by default; reset now asks for confirmation; reading allows counting above target when returning to a completed zikr; stats reopened for Tasbih only.
