# Scaffolding Verification & Gates

## Exit checks (all must pass before reporting done)
- `flutter pub get` clean; every `{{PLACEHOLDER}}` replaced (grep for `{{` returns nothing outside templates)
- `analysis_options.yaml` matches the template: flutter_lints include plus analyzer excludes for `build/**`, generated l10n output, and local-only platform dirs when present (the flutter tool re-adds an `android/**` exclude on every `pub get` — that line is tool-managed and expected, not drift)
- No direct `MediaQuery.of`/`Theme.of`/`AppLocalizations.of` in features or the app root: grep outside `core/utils/extensions/context_extensions.dart` and `core/theme/app_theme.dart` (where the colors/assets accessors live) returns nothing; same for `GoRouter.of`/`Navigator.of` outside `core/router/app_navigation_extensions.dart`, and for inline `TextStyle(` literals outside `AppTextStyles`
- `dart format .` applied; `flutter analyze` zero warnings
- `flutter test` passes (skeleton/smoke tests green)
- `flutter gen-l10n` runs without error when l10n is configured
- `git status` clean of secrets: `key.properties`, `*.jks`, local-only platform dirs, and build output never staged
- Leftover search clean: grep for the old app name, `MyApp`, `MyHomePage`, `_counter`, `Flutter Demo`, and `com.example` — every remaining hit reviewed individually (no blind global replace was used)
- README theme matches the app theme: typing-header and badge colors equal the intake palette tokens (no off-palette hex values in `README.md`)

## Manual device/emulator gate (developer runs, agent lists)
- App launches to the placeholder home in light + dark
- Tap outside a text field closes the keyboard
- Scrolling to top: first card never clipped under the status bar; to bottom: last item clears the gesture/3-button bar; sideways scroll: first/last items align with `screenPaddingX`, nothing clipped at rest
- Text at system scale 2.0 does not overflow; RTL locale renders directionally with automatic `Directionality` (no manual Directionality wrapper) and directional icons (e.g. back) mirror correctly
- Screenshot list produced: one filename per screen × state × light/dark under `screenshots/<feature>/` — developer captures, agent never invents them
- Brand assets verified on device/emulator: launcher icon renders correctly under adaptive masks, Android 12+ splash shows its circle icon on the token background in light and dark system modes, iOS launch screen (if shipped) matches, web icons/manifest (if shipped) render from the same source

## Stop rules
- Gate 1: intake answers confirmed before generation.
- Gate 2: developer verifies the running app before any requirement is marked done.
- No commit, push, dependency addition, or `android/`/`pubspec.yaml` edit beyond the approved intake without explicit developer instruction.
- Report exactly what ran and its result. If a check could not run (no device, no SDK licenses), say so — never claim it passed.

## Testing this skill (when improving it)
Run the skill on a throwaway sample app (different name/domain/locales than any real project). Log every omission or wrong default as a defect, patch the skill/references/templates, then re-run the same sample. A defect fixed only in prose without a template/reference change is not fixed. Promote to the shared playbook only after a clean end-to-end run.
