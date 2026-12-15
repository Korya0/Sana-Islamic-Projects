---
name: scaffolding
description: Use when creating a brand-new Flutter application, scaffolding a new Flutter project foundation, or rebuilding an app codebase from scratch while preserving store identity and signing continuity
---

# Scaffolding

## Overview

Generate a runnable Flutter foundation that already obeys the project standards: clean architecture feature-first, Cubit, GetIt, go_router, gen-l10n, tokenized theme, guarded release signing, and test/docs skeletons. Core principle: **same intake answers in, same foundation out** — everything project-specific arrives through intake, never hard-coded from a previous app.

## When to Use

- Starting a new Flutter app from zero
- Rebuilding an existing published app as a fresh codebase (store identity/signing must carry over)
- Auditing a young project's foundation against the standard and filling gaps

When NOT to use: adding a feature to a mature app (use `coding`), release signing verification/submission (use `build-and-release`), product requirements (use `requirements`).

## Quick Reference

| Step | Reference |
|---|---|
| Collect intake answers, fill `project.md` inputs | `references/intake.md` |
| Generate in order (create → pubspec → core → shell → tests → docs) | `references/generation.md` |
| Verify, manual gates, stop rules | `references/verify.md` |
| Copyable file templates | `assets/templates/` |

## Non-Negotiable Contracts

- **Colors have one source:** `context.colors` backed by a single `AppColors` ThemeExtension. No `colorScheme`/`theme` color getters, no `isDark` checks in widgets.
- **Accessor location is fixed:** the `context.colors`/`context.assets` getters are defined in `app_theme.dart` next to their ThemeExtension registration; every other non-navigation context extension lives in `core/utils/extensions/context_extensions.dart`. Never scatter `Theme.of`/`MediaQuery.of`/`AppLocalizations.of` in screens or root builders — grep in verify must find them only in those two files. Navigation accessors (`canPop`/`go`/`push`/`pop`/`replace`/`popOrGo`/`goNamed`/`pushNamed`) live only in `core/router/app_navigation_extensions.dart` — kept separate in the router folder as the single `GoRouter.of` delegation point; `GoRouter.of`/`Navigator.of` appear nowhere else.
- **Bottom clearance is computed once:** `AppPadding.screenBottom` = `viewPadding.bottom + 16`, defined inside the token/extension layer. Screens never call `MediaQuery` for insets themselves.
- **Scroll insets live inside the scroll:** top inset, `screenPaddingX` start/end, and `screenBottom` after the last item. Horizontal scroll viewports stay full-bleed; padding is content padding inside them. Never wrap a scrollable in `SafeArea`.
- **Root shell does the invisible work once:** tap-outside unfocus (keyboard closes), edge-to-edge with transparent system bars whose icon brightness follows the theme, central text-scale clamp 0.8–2.0, `AppScrollBehavior`. No per-screen reinvention.
- **Secrets stay out:** release signing reads a gitignored local `key.properties`; the keystore lives outside the repo. Local-only platforms (e.g. web for debug) are gitignored, never shipped.
- **No premature dependencies or storage:** add only the foundation set the intake approves (verified on pub.dev); persistence enters only through the `LocalStorage` abstraction and only when the intake chooses an engine (template default: real `HiveLocalStorage` registered at scaffold time; other engines arrive with the first feature that needs them).
- **Theme/Locale cubits are conditional:** generate `ThemeCubit` (`Cubit<ThemeMode>` enum state) whenever light+dark ship — persistence only through the `LocalStorage` abstraction, never direct storage calls in the cubit. Its Hive startup is guarded in `initDependencies()` (logger registered first, in-memory fallback if Hive init fails) so a storage failure never blocks `runApp`. Generate `LocaleCubit` (sealed) only when more than one locale ships **and** manual switching was confirmed; otherwise `supportedLocales` + system locale is enough.
- **Directional icons:** shared back/navigation icons must be directional icon glyphs so they mirror automatically in RTL; never hand-add a manual `Directionality` to fake RTL.
- **Clean template, no leftovers:** default counter/demo code removed, and a final leftover search (old name, `MyApp`, `MyHomePage`, `_counter`, `Flutter Demo`, `com.example`) reviewed hit by hit — no blind global replace.
- **README theme = app theme:** the README's animated header and badges take their colors from the app theme tokens (brand primary for the typing header, secondary for badge backgrounds) — never introduce colors outside the app palette.
- **Brand assets from tokens, no duplicate images:** launcher icon + native splash are generated per shipped platform from a minimal source set (one 1024 icon, one adaptive foreground, splash pair only when backgrounds flip); Android 12+ splash configured; notification icons only with a notifications feature (one monochrome small icon, large reuses foreground).
- **Shared widgets + concise comments:** scaffold generates `AppButton` (primary/outline/text), `AppTextField`, `AppBottomSheet`, `AppDialog`, `AppGap`, `AppDivider`, `AppBackButton` (via the single `AppIcons` source), and `AppToast` on the `toastification` package. Every code comment is one short line — never multi-line documentation above classes or members.
- **No raw strings/colors/numbers in features:** user-visible text comes from l10n (failures map code → localized message), colors from `context.colors`/`AppColorsCommon`, insets and text-scale clamping from context extensions backed by `AppConstants` — never inline literals, `Colors.*`, or `MediaQuery` math in screens. Tokens are named by value with a type prefix (`f16`, `s16`, `r16`, `bw1`, `lh15`); durations live in their own `AppDurations` file named by value too (`ms180`, `s2`) — never feature-named durations like `stateHeaderDuration`. Descriptive names only where a value alone is ambiguous (string codes and role-bound ratios like `sheet90`). Every visible `Text` takes a named `AppTextStyles` style; inline `TextStyle` literals exist only inside `AppTextStyles` itself.
- **Failures gather codes and texts once:** string codes live only in `FailureCodes` inside `core/error/failure.dart`, and each sealed `Failure` subclass owns its `message(l10n)` in that same file — no code→text switch duplicated per feature and no raw code strings elsewhere.
- **Navigation only via context:** `go`/`push`/`pop`/`replace`/`canPop`/`popOrGo`/`goNamed`/`pushNamed` extensions in `core/router/app_navigation_extensions.dart` are the single `GoRouter.of` delegation point; every route carries a path+name pair in the `AppRoutes` constants from scaffold day one (so named navigation works immediately) — never raw path or route-name strings in features.

## Implementation

1. Run the intake in `references/intake.md`; stop at the gate until the developer answers or accepts defaults. Record answers into `.agents/standards/project.md` fields.
2. Generate in the order in `references/generation.md`, copying `assets/templates/` and replacing every `{{PLACEHOLDER}}` from intake. Project-specific values (app name, IDs, palette, fonts, locales) come from intake only.
3. Verify per `references/verify.md`: format, analyze (zero warnings), tests, integration smoke, and the manual device checklist. Report exactly what ran; never claim unrun checks.
4. Stop at the developer gate with the created-files list and manual-check results. **No commit or push without explicit developer instruction.**

## Common Mistakes

| Mistake | Fix |
|---|---|
| Copying a previous app's palette/fonts/deps verbatim | Everything flows through intake placeholders; previous apps only donate *shapes*, not values |
| Computing `MediaQuery` insets in screens | Use tokens/extensions; insets are defined once in the core layer |
| Wrapping scrollables in `SafeArea` | Insets inside the scroll (see contracts) |
| Registering storage/theme persistence at scaffold time | Defer until a feature needs it |
| Skipping the screenshot/test skeleton | Scaffold generates the harness, smoke/integration tests, and the per-state screenshot list (developer captures) |
| Signing release with debug config silently | Guarded release signing from local `key.properties`, with debug fallback only when absent — and say so in the report |

## Real-World Impact

Built and tested by scaffolding a real project foundation end-to-end (analyze clean, app runs with keyboard-dismiss, bar insets, and text clamp verified) before being promoted into the shared playbook.
