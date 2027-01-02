# AGENTS.md

Flutter/Dart: Clean Architecture, feature-first, Cubit/Bloc, GetIt, go_router. Read `.agents/standards/project.md` first (specs/overrides); load others only when needed.

## Commands
- Format: `dart format .`
- Analyze: `flutter analyze` (zero warnings)
- Test: `flutter test`
- Run, codegen, flavors, build: see `.agents/standards/project.md`

## Definition of done
Spec criteria met; format & analyze clean; relevant tests pass (stated honestly); independent review, feature docs, and changelog updated.

## Exploratory tweaks (try-first mode)
Activate **only** when the developer explicitly asks to try/tweak without tests (e.g. "جرّب كده", "عدّل من غير تيست", "just try it"). The default remains the Definition of done above.
- Edit only what the developer described; keep edits small, local, and easily reversible. No dependencies, `android/`/`ios/`/`pubspec.yaml`/CI edits, deletes/renames, commits, or pushes in this mode (the Boundaries Ask-first/Never lists still apply in full).
- Skip format, analyze, tests, docs, and screenshots unless the developer asks for a specific check or a command is needed to try the change. Run no broader verification than requested.
- Report the changed files and say plainly "not verified". Never claim analyze/tests passed unless actually run in this mode. Exploratory edits are never "done", never `[x]`, never Production.
- Promotion: when the developer says it works / keep it, immediately complete the Definition of done for the touched scope (format, analyze zero warnings, relevant tests added/updated and run, docs/screenshots if behavior or UI changed). An independent fresh-context review of the promoted diff must pass before it counts as done or is committed. If the developer rejects it, revert only those edits when asked.

## Load before you act
| Doing | Read |
|---|---|
| Structure, Cubit/Bloc, DI, routing, errors | `.agents/standards/architecture.md` |
| Writing any Dart, naming, logging | `.agents/standards/code-style.md` |
| Views, themes, tokens, l10n/RTL, a11y, scrolling | `.agents/standards/ui.md` |
| API, storage, auth, permissions, packages | `.agents/standards/data-and-integration.md` |
| Writing or running tests | `.agents/standards/testing.md` |
| Lists, animation, startup, slowness | `.agents/standards/performance.md` |
| Commit, branch, PR, handoff | `.agents/standards/git-and-workflow.md` |
| Specs, feature docs, screenshots, decisions | `.agents/standards/documentation.md` |
| Starting feature, large change, multi-step flow | skill: `orchestrator` |
| Requirements or feature spec | skill: `requirements` |
| Implementing spec, integration, refactor | skill: `coding` |
| Diagnosing/fixing a bug or regression | skill: `debugging` |
| Test plan, writing tests, verification | skill: `testing` |
| Reviewing a diff, PR, or completed feature | skill: `code-review` |
| Profiling/optimizing slowness, memory, size | skill: `performance` |
| Release builds (APK/AAB/IPA) or store check | skill: `build-and-release` |
| Closing feature docs, READMEs, decisions | skill: `documentation` |
| Creating/optimizing Islamic SVG icons | skill: `islamic-app-icons` |
| Creating/optimizing Lottie animations | skill: `lottie-maker` |

## Rules that override your defaults
- Views are `FooView`, never `FooScreen`. No logic, HTTP, storage, raw numbers, or raw strings in widgets (use tokens/l10n).
- Every visible `Text` uses a named `AppTextStyles` style (`fontNNWweightColorRole(context)`); add any needed style to `AppTextStyles` first (sizes from `AppSpacing`, heights from `AppConstants`). Never inline `TextStyle(...)` literals or rely on default Material text styles for branded text (buttons, fields, dialogs, toasts, and state views included).
- Features never import other features. `core/` imports no feature except `core/di/` and `core/router/`. Shared code goes to `core/`.
- One GetIt container: resolve only in `core/di/`, route builders, and `BlocProvider.create`; never in `build()` or data/domain.
- In Cubit/Bloc, check `isClosed` before `emit` after `await`. Cubits never call other cubits.
- Directional geometry only (`EdgeInsetsDirectional`, `TextAlign.start`). No `SafeArea` around scrollables. Disable overscroll via `AppScrollBehavior`.
- Every screen uses the padding tokens in `project.md` (`screenPaddingX` on the sides; `AppPadding.screenBottom` = bottom inset + 16 at the bottom). Scrollables carry top/side/bottom insets inside the scroll so nothing clips under the status or navigation bars — no exceptions per screen.
- Use `AppPressable` for taps and `AppToast` for toasts (no `SnackBar`). Centralize `edgeToEdge` and tap-to-unfocus at the app root.
- Secrets and tokens: never in code, assets, or logs. Tokens go in secure storage.
- Verify every package exists on pub.dev before adding it.
- Never weaken, skip, or delete a test to get green. A bug fix starts with a failing regression test.
- Do not hand-edit generated files.
- If scope outgrows the spec, stop and update it; do not patch around. Small tweaks (color, spacing, text) skip the full cycle.
- If a decision is missing from `project.md`, ask; do not choose.
- Never mark spec `[x]` or write Goal, Out of Scope, or Open Questions yourself; ask.
- Screenshots: when a device/emulator is connected in debug mode, agents can capture real-device screenshots directly via `flutter drive` + `integrationDriver(onScreenshot: ...)` into `screenshots/<feature>/` (see `.agents/standards/documentation.md`); delete temporary driver/test files immediately after, and never alter production code in `lib/` just to capture a state.

## Boundaries
- **Allowed without asking:** read files; edit in `lib/`, `test/`, `docs/`, `screenshots/`; run format, analyze, and tests.
- **Ask first:** add/upgrade/remove a dependency; edit `android/`, `ios/`, `pubspec.yaml`, CI, or build config; delete files; change public APIs or the data schema; commit.
- **Never:** push; force-push; rewrite history; edit lockfiles by hand; commit secrets; run destructive commands; disable lints or tests to get green.

## Router rules (core/router/)
- The router registers routes and provides cubits only; it never passes callbacks (`onXxx`) to views and never performs navigation on behalf of views.
- Views own their internal navigation using `context.pushNamed`/`context.pop`/`context.popOrHome` via `core/router/app_navigation_extensions.dart`.
- Path parameters such as `categoryKey` are declared in `*Routes` path constants (e.g. `/reader/:categoryKey`) and read safely (`state.pathParameters['categoryKey'] ?? ''`) — never as a raw bare string.
- No `Column`/`Row`/`Expanded`/spacing widgets inside a route `builder`; layout belongs to the feature's own widget.

## Where things live
Features: `docs/modules/features/<feature>/`. Decisions: `docs/decisions.md`. Backlog: `docs/backlog.md`. Screenshots (developer): `screenshots/<feature>/`. Update `status.md` each session.
