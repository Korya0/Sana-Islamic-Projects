# Home

The main home scaffold. It only draws the shell (standard screen padding); the feature sections are composed into it by the app router as widget slots, so the home never imports a feature.

- `adhkarSection` — the adhkar section (section header + categories card), wired by `core/router/features/adhkar_router.dart`.
- The tasbeeh card joins above the adhkar section in phase P2.

Screenshots (developer-captured): `screenshots/home/` — `home_default_light.png`, `home_default_dark.png`
