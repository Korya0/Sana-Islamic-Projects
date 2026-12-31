# Architecture

Load when: creating features, moving code, choosing state/DI/routing, reviewing structure.
Base: Flutter's app-architecture guide (docs.flutter.dev/app-architecture; it calls itself "guidelines, not steadfast rules") adapted to Clean Architecture feature-first with Cubit/Bloc and GetIt. Any deviation goes in `project.md` as an Override.

## Folder structure (fixed across projects)
```
lib/
  main.dart                  calls AppInitializer, runs App
  app.dart                   MaterialApp.router, global providers, theme, l10n
  core/                      cross-cutting; imports no feature except di/ & router/ wiring
    cubit/<domain>/          theme, locale
    constants/               assets, durations, keys
    app_initializer.dart     bootstrap sequence (called from main)
    di/                      service_locator.dart, features/<feature>_di.dart
    error/                   failure, result, error_reporter
    router/                  app_router.dart (AppRoutes path+name pairs), app_navigation_extensions.dart, features/<feature>_router.dart
    services/storage/        local storage abstraction + engine impl + storage keys
    theme/                   app_theme, app_colors, app_assets_theme, app_spacing, colors/, fonts/, icons/
    utils/                   extensions/ (context extensions), logging/ (logger, bloc observer)
    widgets/                 shared widgets, incl. animations/, states/, overlays/, controls/
  features/<feature>/
    data/{repositories, data_sources, models}
    domain/{entities, repositories, use_cases}     optional, per feature
    presentation/{cubits, views, widgets}
  l10n/                      gen-l10n ARB files and output
```
Extra folders only when needed: data `mappers/ services/ constants/`; domain `params/ validators/ enums/ extensions/`; presentation `utils/ extensions/`. One public class per file, `snake_case`.

## Dependency direction
- `presentation -> domain <- data`. With no domain: `presentation -> data`.
- Domain is pure Dart (no Flutter, no data imports). A `Model` never leaks through a domain contract.
- `core` imports no feature except the composition-root wiring files in `core/di/` and `core/router/`. Features import `core` and themselves only. **No feature imports another feature.** If two features need the same thing, move it to `core` (if infrastructure) or reconsider the boundary.

## Domain layer: decided per feature
Official guidance: the domain layer is optional because "not all applications or features within an application" need it. Add use cases only when logic (1) merges several repositories, (2) is complex, or (3) is reused by several cubits. Repositories must never know each other.
- **Without domain:** `data/` holds models plus the repository (abstract `interface class` and `Impl`); the Cubit calls the repository directly.
- **With domain:** `domain/` holds entities, the repository contract, and use cases; `data/` holds `Impl`s and models. A Model extends its entity; convert with `fromJson/toJson/fromEntity`.
- Record the choice and why in the feature spec. Start without; add when the triggers appear. Do not add a use case per call "for consistency".

## State: Cubit / Bloc
- Cubit by default. Bloc only when events need transformers (debounce, concurrency) or event traceability.
- State: `sealed class <Feature>State`; variants are `final class` in the same file, named for the real condition (`Initial`, `Loading`, `Loaded`, `Empty`, `Failed`...). Explicit states, not scattered booleans. When variants share fields, group them under a `sealed` intermediate state class, never `abstract base`: a base class can be extended outside the library, so views lose exhaustive switches and need a fallback branch. Exception: an app-wide cubit whose whole state is one persisted framework enum (e.g. `ThemeCubit` over `ThemeMode`) uses `Cubit<ThemeMode>` directly — no sealed hierarchy needed.
- Layout: `presentation/cubits/<name>/<name>_cubit.dart` + `<name>_state.dart`. Cubits and Blocs share the folder.
- After any `await`, check `isClosed` before `emit`.
- Optimistic update rollback reads the latest `state` and reverts only the affected part, never a snapshot. `Loading` and `Error` states keep last known data when useful. Nullable `copyWith` fields use `T? Function()?` so explicit set-to-null works.
- One-shot actions with feedback (`copyText`, share) use a shared helper, not a Cubit.
- Cubits do not hold `BuildContext`, do not call other cubits (coordinate in the view with `BlocListener`, or through a repository stream), and never call GetIt.
- Views use `BlocBuilder` with `buildWhen`, or `BlocSelector`, scoped to the smallest subtree; `BlocListener` for one-off effects (navigation, snackbars).
- A `BlocObserver` is installed in `AppInitializer` (`core/utils`).
- Cubits shared across the app (theme, locale) live in `core/cubit/<domain>/` and are provided in `app.dart`.

## Dependency injection: GetIt
There is no single official standard for GetIt layout, so this is a community-practice decision: one container and one composition root. (Do not add a second DI container.)
1. One container, `GetIt.instance` aliased `getIt`. Wiring lives in `core/di/service_locator.dart`.
2. Per-feature registration: if the feature has more than about 4 registrations, a `setup<Feature>Dependencies(GetIt getIt)` function in `core/di/features/<feature>_di.dart` that `initDependencies()` calls. Otherwise register directly in `service_locator.dart`. Core services register there too.
3. Lifetimes: services, data sources, repositories: lazy singleton. Cubits/Blocs: factory (new per view). App-wide cubits: singleton.
4. Constructor injection everywhere. `sl<T>()` is called only in the injector, route builders, and `BlocProvider(create: ...)`.
5. Order: `AppInitializer.initialize()` runs `initDependencies()` (async setup + registration), then `runApp`. Tests reset the container and register fakes.

**What not to register:** stateless pure helpers (renderers, measurers, mappers, calculators) are constructed where used, with optional constructor/parameter injection for tests; register a type when it owns a platform channel, stream, timer, cache, or shared mutable state. A stateful helper whose state is per-cubit (e.g. `CountCooldown`) is created inside that cubit's factory, never as a shared singleton.

## Routing: go_router
- Path/name constants as path+name pairs in `AppRoutes` inside `core/router/app_router.dart` (split into `app_routes.dart` only when the route list outgrows the file); no magic strings. A route with arguments uses typed args extending a base in `core/router` (added with the first parameterized route; args carry IDs, not whole objects).
- A feature with 2+ routes exposes `List<RouteBase>` from `core/router/features/<feature>_router.dart`; a feature with one route is registered directly in `core/router/app_router.dart`. `app_router` aggregates them. A feature never imports `app_router` or another feature's routes; cross-feature navigation uses path constants from `core/router`. Views never import other views; route-argument classes (`...Args`) live in their own file, not inside a view.
- Bottom navigation uses `StatefulNavigationShell` and a `const List<BottomNavTabConfig>`; the bottom bar is presentational only (no router or cubit logic).
- Auth redirects live in the router `redirect`. Deep-link ready from day one. App-level destinations never use raw `Navigator.push`. Pass IDs, not whole objects.
- Stricter alternative (multi-package monorepos, Very Good Ventures): all route definitions in the app layer and features report events via callbacks. Choose it per project in `project.md` if features must be fully isolated.

## Errors across layers
- Repositories and services return `Result<T>`: `Success<T>` / `FailureResult<T>`, consumed with pattern matching. Failures extend a sealed `Failure` (for example `UnknownFailure`, `NetworkFailure`, `ValidationFailure`, `LocationFailure`, `LocationPermissionFailure`, `MicrophonePermissionFailure`, `MicrophoneSettingsFailure`, `QuranInitFailure`, `QuranShareFailure`, `ShareFailure`; extend as needed).
- The data boundary catches, logs, and converts to `Failure`. Cubits translate a failure to a state and do not log. Views map the failure to localized text (l10n needs `BuildContext`, so states carry the failure or a code, not final user text). A raw exception never reaches an upper layer.
- Logging rules: `code-style.md`.

## Environments
Abstract repository contracts plus flavors (dev/staging/prod) selected through config in the composition root. No scattered `kDebugMode` forks inside business logic.

## Checklist: new feature
- [ ] Folders per structure; domain decision recorded in the spec
- [ ] Repository contract + Impl + fake for tests
- [ ] Registered in GetIt (own `_di` only if over the threshold); route registered
- [ ] All states modeled: loading, empty, error, offline, content
- [ ] No cross-feature imports; `core` imports no feature
- [ ] No meaningful string/number literals in data/domain: JSON/channel keys collected in `*_keys.dart` / `StorageKeys`; ranges and defaults in token constants
- [ ] Loading skeleton reuses the real widget's layout and dimensions; static chrome (headers, known titles/labels) renders real — only data-bound parts become placeholders
- [ ] Decisions logged in `docs/decisions.md`

Verify: reviewer checks import direction, that no widget touches data classes or `sl`, and `isClosed` after awaits.
