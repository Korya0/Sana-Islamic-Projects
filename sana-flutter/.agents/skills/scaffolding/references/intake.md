# Scaffolding Intake

Ask everything in one session; the developer may answer "default" per item. Never choose silently for a missing decision — record `TBD` in `project.md` and flag it at the gate.

## Identity
- App display name, Android `applicationId` (+ namespace), iOS bundle id if shipped
- One-line description/tagline (goes into the pubspec `description:` and the README header)
- Platforms shipped vs local-only (e.g. web for debug: generated but gitignored, never shipped)
- Minimum OS versions; Flutter/Dart version (pin the current SDK or follow latest stable)
- Orientation: portrait-locked (default for mobile apps) or free

## Languages
- Shipped locales, default first; RTL yes/no
- Manual language switching at runtime? Persisted after restart? (No switching → no `LocaleCubit`; persisted → only through the `LocalStorage` abstraction)
- Template arb locale = default locale; arb dir + output dir for gen-l10n

## Decisions table (maps 1:1 to `project.md`)
- Backend: none now / service name later — HTTP client only when a backend exists (Dio if chosen)
- JSON/models: manual vs code generation (if codegen, record the exact command)
- Local storage: chosen engine, but **introduced only when a feature needs persistence**
- Themes: light/dark/single; fonts per shipped script (name every family + weights)
- Generated files committed? (defaults: `pubspec.lock` + gen-l10n output yes, other generated no)
- Routing: single app-layer router vs per-feature routers
- No-needless-scroll widget test: enabled or not

## Theme values
- Palette per brightness (primary/secondary/error/success/info/scaffold/surface/text/divider) or "use defaults from template"
- Theme switching: system only / manual / system+manual (default recommendation: generate `ThemeCubit` whenever light+dark ship; persisted only through the `LocalStorage` abstraction, never direct storage in the cubit)
- Spacing scale and radius scale (defaults: spacing 4/8/12/16/24/32, radius 8/12/16/24)
- Breakpoints: mobile-only or compact/medium/expanded values
- Design source: Figma link or code-first; any always-applied deviations (e.g. RTL mirroring)

## Brand assets (icon & splash)

- Icon mode: single (default) or light/dark pair? Splash mode: single or light/dark pair?
- Android 13 themed (monochrome) icon wanted?
- Source images provided at the specs in `icon-splash.md` (1024 icon, adaptive foreground, splash pair only if chosen) — request each image once, never near-duplicates
- Notifications planned in v1? (If yes: one monochrome small icon; large icon reuses the adaptive foreground — see `icon-splash.md`)

## Signing & versioning (only if the app already exists on a store)
- Old versionCode (new uploads must exceed it; record the starting version here)
- Upload keystore location **outside** the repo + alias; passwords stay in local `key.properties` only — never ask the developer to paste secrets into chat/docs; reference paths only

## Dependencies
- Foundation set proposed by the skill (bloc/Cubit, get_it, go_router, flutter_localizations are the playbook defaults) — each addition needs developer approval and a pub.dev existence check. Nothing else enters at scaffold time.

## Output
Filled `.agents/standards/project.md` sections: Identity, Per-project decisions, Design tokens, Commands, Dependencies in use, Environments and config, Domain terminology, Overrides, Known gotchas. Then stop at Gate 1 (developer confirms) before generating.
