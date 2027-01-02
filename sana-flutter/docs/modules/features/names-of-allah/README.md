# Names of Allah (أسماء الله الحسنى)

> **Last reviewed:** 2027-01-02
> **Status:** Stable

## Purpose & Scope
- **Goal:** browse the 99 Names of Allah offline, search them in Arabic, and read each name's meaning, explanation, Quranic verses, Hadith evidence, scholarly statements, and related names.
- **Out of scope:** favorites, audio pronunciation, memorization quiz, a per-name tasbih counter, daily-name notifications (developer decisions in `spec.md`).

## Sources of Truth
- `lib/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart` (load, diacritic-insensitive search, query kept across loading)
- `lib/features/names_of_allah/presentation/widgets/detail/name_detail_sheet.dart` (bottom-sheet details of the tapped name: hero card, optional sections, related names resolved for display)
- `lib/features/names_of_allah/data/repositories/names_of_allah_repository.dart` (asset load, in-memory cache, `Failure` mapping)
- `lib/core/router/features/names_of_allah_router.dart` (grid route, Home section builder)
- `assets/json/names_of_allah/asma_allah_alhusna.json` (bundled content)

## Glossary
| Term | Meaning |
|---|---|
| Name | one of the 99 entries (`id` 1–99). |
| `nameArabic` | the diacritized form shown in the UI. |
| `name` | the un-diacritized form used for matching. |
| Related names | `related_names` entries resolved to other names and shown as chips. |

## Architecture & Flow
```mermaid
flowchart TD
  Home[Home route] --> Section[NamesOfAllahHomeSection]
  Section --> GridView[NamesOfAllahView]
  GridView --> Cubit[NamesOfAllahCubit]
  GridView --> Sheet[NameDetailSheet]
  Cubit --> Repo[NamesOfAllahRepositoryImpl]
  Repo --> DS[NamesOfAllahLocalDataSource]
  DS --> Asset[bundled JSON asset]
```
The grid route creates its `NamesOfAllahCubit` (factory); tapping a name opens `NameDetailSheet` with the tapped model and related names resolved from `allNames` for display. The Home never imports the feature: `home_sections.dart` calls `buildNamesOfAllahHomeSection` from `core/router/features/names_of_allah_router.dart`.

## State & UI
- Home entry: `NamesOfAllahHomeSection` renders a minimal cardless icon with the title underneath (composed via `buildNamesOfAllahHomeSection` in `core/router/`).
- Grid: `Initial`/`Loading` (bones-only skeleton), `Loaded` (grid inside a single full-height `AppCard` that mirrors the Adhkar home section card, or empty-search state with a clear button), `Error` (retry). Search uses `AppSearchTopBar` directly with a smooth horizontal Search Expand animation.
- Details: tapping a name opens `NameDetailSheet` (a bottom sheet over the still-loaded grid using `ClampingScrollPhysics` so short sheets do not bounce) with the hero card and every non-empty section of that name; structured Quranic evidence uses `QuranSurahBanner` and the Hafs font (`fontQuranReadingW400Primary`) so Arabic-Indic digits render inside the ornate ayah-end marker. There is no detail screen, detail route, or previous/next navigation.
- Closing the sheet (close icon, drag, or barrier) returns to the grid exactly as left — search query and scroll position untouched.
- Related names in the sheet are resolved (hamza/diacritic-insensitive) to their diacritized forms and shown as display-only chips.
- A query typed while the names are loading is applied as soon as they arrive.

## Data & Storage
Read-only bundled JSON asset (`rn0x/Names_Of_Allah_Json`, MIT, Dr. Saeed Al-Qahtani's explanation). The repository parses it once and caches the list in memory. No Hive keys, no network.

## Edge Cases & Limitations
- Search matches `name`, `nameArabic`, or `meaning` after stripping diacritics and collapsing whitespace.
- The sheet always shows the tapped name's own bundled data; there is no id lookup, not-found state, or URL to keep in sync.
- Book metadata (`book_reference`, `sources`) was stripped from the bundled JSON and is never shown.

## Decisions
### D-001: Bundled JSON instead of a backend
- **Decision:** ship the dataset as an app asset and read it locally.
- **Reason:** the project is offline-first with no backend.
- **Rejected alternatives:** a remote API and cloud sync of the content.
- **Date:** 2026-12-14
- **Status:** Active

### D-002: The route follows the shown name without recreating the cubit
- **Decision:** the detail view reports id changes through `onIdChanged`; the route replaces itself with `replaceNamed`.
- **Reason:** keeps the URL and back behavior correct while one cubit survives, because go_router's page key is the route pattern, not the id.
- **Rejected alternatives:** pushing a route per name (reload flash, growing stack) and leaving the URL stale.
- **Date:** 2026-12-19
- **Status:** Superseded by D-003

### D-003: Details in a bottom sheet instead of a detail screen
- **Decision:** delete the routed detail screen (and its URL sync, previous/next controls, and related-name navigation); tapping a name opens `NameDetailSheet` with all of that name's data organized in sections.
- **Reason:** reading one name's evidence never needed a screen, a stack entry, or name-to-name navigation; the sheet keeps the grid context and search state untouched.
- **Rejected alternatives:** keeping the detail screen for deep-linking a single name.
- **Date:** 2026-12-29
- **Status:** Active

## Tech Debt / Incomplete
- The 99-name asset test reads the real `rootBundle`.

## Screenshots
The composed showcase covers the names list, loading skeleton, error state, search, empty search results, and the `NameDetailSheet` in light and dark themes. Individual device captures are kept in [`screenshots/asma/`](../../../../screenshots/asma/).

![Names of Allah showcase: six states in light and dark themes](../../../../screenshots/asma/asma-showcase.png)
