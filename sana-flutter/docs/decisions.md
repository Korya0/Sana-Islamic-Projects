# Decision log

Format: date | decision | alternatives rejected | reason

2026-12-14 | No backend for v1; HTTP client deferred | Dio or a hosted backend now | Owner has not decided yet
2026-12-14 | Manual JSON models; no build_runner/json_serializable/freezed | Code generation | Simplicity for v1
2026-12-14 | Hive via HiveLocalStorage behind the LocalStorage abstraction | In-memory storage only | Owner choice; theme choice survives restarts
2026-12-14 | Light and dark themes with ThemeCubit defaulting to system | Single theme or no theme cubit | Owner choice
2026-12-14 | Arabic only for v1 (default ar, RTL); no LocaleCubit | Arabic plus English with manual switching | Only one locale ships in the intake
2026-12-14 | Single app-layer GoRouter; every route carries a path and name pair | Per-feature routers | Owner choice; simplicity
2026-12-14 | Web is a local-only gitignored debug platform | Ship web | Faster local checks; web is never shipped
2026-12-14 | Launcher icon and splash are light/dark pairs with the Android 12 splash block | Single icon and splash | Preserved brand sources provide light and dark sets; the dark scaffold is black
2026-12-14 | Guarded release signing from local android/key.properties; keystore outside the repo; version 1.0.0+6 | Debug signing for release | Store continuity; versionCode must exceed published release 5
2026-12-14 | pubspec.lock and gen-l10n output are committed; other generated output is ignored | Ignore all generated output | Reproducible builds without diff noise
