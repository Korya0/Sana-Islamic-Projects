# Names of Allah (أسماء الله الحسنى)

> **Last reviewed:** 2026-12-28
> **Status:** In development

## Purpose & Scope
- **Goal:** browse the 99 Names of Allah offline, search them in Arabic, and read each name's meaning, explanation, Quranic verses, Hadith evidence, scholarly statements, and related names.
- **Out of scope:** favorites, audio pronunciation, memorization quiz, a per-name tasbih counter, daily-name notifications (developer decisions in `spec.md`).

## Sources of Truth
- `lib/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart` (load, diacritic-insensitive search, query kept across loading)
- `lib/features/names_of_allah/presentation/views/names_of_allah_detail_view.dart` (routed state ownership, scroll position, back and ID reporting)
- `lib/features/names_of_allah/presentation/widgets/detail/name_detail_view_chrome.dart` (detail scaffold and loading/error/not-found/content states)
- `lib/features/names_of_allah/presentation/widgets/detail/name_detail_loaded_content.dart` (hero card and optional detail sections)
- `lib/features/names_of_allah/presentation/utils/name_detail_related_resolver.dart` (related-name matching)
- `lib/features/names_of_allah/data/repositories/names_of_allah_repository.dart` (asset load, in-memory cache, `Failure` mapping)
- `lib/core/router/features/names_of_allah_router.dart` (routes, Home section, route sync)
- `lib/core/utils/text/arabic_text.dart` (Arabic input and search normalization)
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
  Detail[NamesOfAllahDetailView] --> Cubit
  Cubit --> Repo[NamesOfAllahRepositoryImpl]
  Repo --> DS[NamesOfAllahLocalDataSource]
  DS --> Asset[bundled JSON asset]
  Detail -. onIdChanged .-> Router[go_router replaceNamed]
```
The grid and detail routes each create their own `NamesOfAllahCubit` (factory). The Home never imports the feature: `app_router.dart` composes the Home section and wires the tap.

## State & UI
- Grid: `Initial`/`Loading` (bones-only skeleton), `Loaded` (grid, or empty-search state with a clear button), `Error` (retry).
- Detail: the same states plus a not-found state for an unknown or missing id; Previous is disabled on 1 and Next on 99; related chips switch names in place.
- Back exits the detail route (falling back to Home if opened directly); Previous and Next are inside the hero card around the selected name, and related-name navigation replaces the shown name without adding detail routes to the back stack.
- The URL follows the shown name while one detail Cubit remains alive.
- A query typed while the names are loading is applied as soon as they arrive.

## Data & Storage
Read-only bundled JSON asset (`rn0x/Names_Of_Allah_Json`, MIT, Dr. Saeed Al-Qahtani's explanation). The repository parses it once and caches the list in memory. No Hive keys, no network.

## Edge Cases & Limitations
- Search matches `name`, `nameArabic`, or `meaning` after stripping diacritics and collapsing whitespace.
- A malformed or out-of-range id shows the not-found state; back falls back to Home when the route was opened directly.
- The URL sync relies on go_router's page key being the route pattern, so replacing the route updates the URL without recreating the cubit.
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
- **Status:** Active

## Tech Debt / Incomplete
- Screenshots (spec Part 4) are deferred: the developer closed the feature on 2026-12-19 and will capture the full state set later under `screenshots/names_of_allah/` (same as Adhkar and Qibla).
- Review polish left intentionally: `_buildLoaded` is long, and the 99-name asset test reads the real `rootBundle`.

## Screenshots
Deferred (see Tech Debt).
