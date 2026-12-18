# Discovery: Names of Allah (أسماء الله الحسنى)

> **Date:** 2026-12-19
> **Mode:** Explore
> **Stage:** C Specify (awaiting Gate 1 approval)

Working document. After the spec is approved, `spec.md` is the source of truth; this stays as history.

## Inputs
- Developer request: start building the Names of Allah (أسماء الله الحسنى) feature on branch `feature/names-of-allah`.
- Approved data source: [`rn0x/Names_Of_Allah_Json`](https://github.com/rn0x/Names_Of_Allah_Json) (`v1.0.0`, MIT license, `asma_allah_alhusna_saeed_alqahtani.json`, 422.7 KB raw / ~100–120 KB compressed in APK/AAB). Based on «شرح أسماء الله الحسنى في ضوء الكتاب والسنة» by Dr. Saeed bin Ali bin Wahf Al-Qahtani.
- Layout direction from developer:
  - Home entry card next to the Qibla card (`buildQiblaHomeSection`).
  - Dedicated `NamesOfAllahView` with a Grid layout similar to Home Adhkar cards.
  - Dedicated `NamesOfAllahDetailView` for full details.
  - Copy to clipboard (no `share_plus` package).

## Constraints
| Constraint | Rules out | Requires |
|---|---|---|
| No backend / offline-first (`decisions.md` 2026-12-14) | Remote content updates, cloud sync of favorites | Bundled `assets/json/names_of_allah/asma_allah_alhusna.json` + local Hive via `LocalStorage` |
| Arabic only for v1, RTL (`project.md`) | English translations UI | Authentic Arabic script, RTL layout, `Cairo` + `AmiriQuran` fonts |
| Android only shipped (`project.md`) | iOS-specific polish | Web debug compatibility (no unguarded `dart:io`) |
| Religious content accuracy (`requirements` Hard Rule 6) | Agent-invented meanings or hadith | Use approved `rn0x/Names_Of_Allah_Json` verbatim; developer verifies before release |
| Clean Architecture + `AppTextStyles` + `AppPadding` (`AGENTS.md`) | Inline `TextStyle`, raw numbers, cross-feature imports | `lib/features/names_of_allah/`, Home section via `core/router/` |

## Candidate features (Proposed Scope Cut)
| ID | Feature | Category | Why | Effort | Depends on | Verdict (Proposed) | Reason |
|---|---|---|---|---|---|---|---|
| C-01 | Home entry card (next to Qibla) + 99 Names Grid (`NamesOfAllahView`: number, Arabic name, short meaning) | Core | Main entry & browsing experience | S | Bundled JSON | **In** | Core requirement; grid items scroll inside card like Home Adhkar card |
| C-02 | Dedicated detail view (`NamesOfAllahDetailView`: `explanation`, `quran_evidence` in `AmiriQuran`, `hadith_evidence`, `scholarly_statements`, clickable `related_names`; no `book_reference`) | Core | Full reflection and authentic references | M | C-01 | **In** | Approved by developer; omit book name/page/URL |
| C-03 | Instant Arabic search (matches `name` stripped of tashkeel + `meaning`; Arabic letters only via `AppValidators`) | Expected | Fast lookup among 99 names | S | C-01 | **In** | Approved with Arabic-only input validation |
| C-04 | Copy name + meaning/explanation to Clipboard (no `AppToast`, relies on system copy feedback) | Expected | Quick sharing without extra packages | S | C-01/C-02 | **In** | Approved without app toast |
| C-05 | Favorites / Bookmarking persisted locally via `LocalStorage` | Expected | Save names for reflection & memorization | S | C-01, `LocalStorage` | **Out** | Developer does not want favorites |
| C-10 | Previous / Next navigation inside `NamesOfAllahDetailView` | Expected | Smooth reading across names without returning to grid | S | C-02 | **In** | Approved by developer |
| C-06 | Audio pronunciation per name (99 MP3s) | Nice-to-have | Pronunciation aid | M | Audio assets | **Out** | Developer excluded audio |
| C-07 | Memorization quiz / flashcards | Differentiator | Interactive learning | L | C-01 | **Out** | Developer excluded quiz/flashcards |
| C-09 | Daily Name notification / home-screen widget | Nice-to-have | Daily engagement | L | Native widget / notifications | **Out** | Developer excluded notifications/widget |
| C-08 | Built-in Tasbih counter per name | Nice-to-have | Dhikr counting | M | — | **Out** | Developer excluded; belongs to `Tasbih` feature |

## Implications
- **No new packages needed:** JSON asset loading, `LocalStorage` (Hive), `Clipboard`, `AppToast`, `AmiriQuran` font, and `GoRouter` are all already in the project.
- **Empty optional sections in JSON:** Some names have empty `scholarly_statements`, `hadith_evidence`, or `related_names` arrays; `NamesOfAllahDetailView` must hide empty sections cleanly.
- **Clickable `related_names`:** `related_names` contains Arabic strings (e.g., `"الآخر"`). Matching against `name` (or `name_arabic` stripped) allows jumping directly to the related name's detail view.

## Conflicts
| Conflict | Alternatives (trade-offs) | Recommended | Decision |
|---|---|---|---|
| **Audio (C-06) vs Asset availability & size** | 1) Defer to Later 2) Record/source 99 MP3s now | Defer to Later | Pending confirmation |
| **Per-name Tasbih (C-08) vs `Tasbih` feature** | 1) Keep Out (dedicated feature) 2) Duplicate counter here | Out (belongs to `Tasbih`) | Pending confirmation |

## Platform differences
| Topic | Android | iOS | Web / Desktop | Choice |
|---|---|---|---|---|
| Local JSON + Hive + Clipboard | Full support | Not shipped | Local debug supported | Same everywhere |

## Content, legal, privacy
- **License & Attribution:** MIT License (`rn0x/Names_Of_Allah_Json`, sourced from «شرح أسماء الله الحسنى في ضوء الكتاب والسنة» by Dr. Saeed bin Ali bin Wahf Al-Qahtani).
- **Content verification:** Needs human verification by developer before release.
- **Privacy:** 100% offline, zero data collection.

## Gap check
| # | Finding | Class (Blocker / Ask / Assume / Note) | Proposed default | Resolution |
|---|---|---|---|---|
| 1 | Favorites filter UI in `NamesOfAllahView` | Ask | Filter chips ("الكل" / "المفضلة") below search bar | |
| 2 | Prev/Next navigation inside `NamesOfAllahDetailView` | Ask | Bottom prev/next buttons (or PageView) to move between 1..99 | |
| 3 | `book_reference.url` (`shamela.ws`) handling | Ask | Display book name, chapter, and page as reference text (no external `url_launcher` needed) | |
| 4 | States: loading, search-empty, favorites-empty, error with retry | Assume | Loading via `AppSkeleton`; empty search with "مسح البحث"; empty favorites message; error with retry | |
| 5 | Copy format | Assume | Copies `name_arabic` + `meaning` (and optional `explanation` or source attribution) via `Clipboard` + `AppToast` | |
