# Discovery: Qibla

> **Date:** 2026-12-18
> **Mode:** Explore
> **Stage:** Approved

Working document. After the spec is approved, `spec.md` is the source of truth; this stays as history.

## Inputs
- Reference implementation in previous app: `D:\flutter_workspace\flutter_Projects\muslim_app` (`lib/features/qibla/`, `lib/core/router/views/settings_qibla_section.dart`, `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`)
- Project standards & decisions: `.agents/standards/project.md`, `docs/decisions.md`, `docs/backlog.md`, `docs/modules/README.md`

## Constraints
| Constraint | Rules out | Requires |
|---|---|---|
| Android only (`minSdk 24`), iOS not shipped, Web is local-only debug | Shipping iOS-specific location/compass behavior or relying on web sensors | Android permissions (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`) and graceful fallback on Web debug |
| No backend for v1; offline-first | Remote geocoding/reverse-geocoding APIs or online map tiles | Local spherical trigonometry Qibla calculation from device coordinates |
| Arabic only (`ar`), RTL | Hardcoded English strings or LTR-only geometry | All strings in `app_ar.arb`, directional geometry (`EdgeInsetsDirectional`, `TextAlign.start`) |
| Ask-first for packages & `android/` / `pubspec.yaml` | Silently adding `geolocator`, `sensors_plus`, `permission_handler`, or manifest permissions | Explicit owner approval for new dependencies and Android manifest entries |
| Performance & battery (`performance.md`) | Keeping magnetometer/accelerometer/GPS streams active in background | Pause/cancel sensor and location subscriptions on `paused`/`hidden`, resume on `resumed` |
| Accessibility (`ui.md`, `project.md`) | Locking text scale or ignoring reduce-motion | Support text scaling up to `2.0x`, `Semantics` on compass dial, and `shouldReduceMotion` for animations |

## Candidate features
| ID | Feature | Category | Why | Effort | Depends on | Verdict | Reason |
|---|---|---|---|---|---|---|---|
| C-01 | Magnetometer availability check & unsupported state | Core | Devices without a magnetometer cannot show a live compass | S | `sensors_plus` (ask-first) | In | Essential hardware guard |
| C-02 | Location permission & GPS service flow (ask, denied -> app settings, GPS off -> location settings, auto-recheck on resume) | Core | Qibla bearing requires user coordinates | M | `geolocator`, `permission_handler`, manifest permissions (ask-first), `LocationService` | In | Core permission & GPS lifecycle |
| C-03 | Local Qibla bearing calculation & live location updates | Core | Computes direction to Kaaba accurately from coordinates | S | C-02 | In | Core domain calculation |
| C-04 | Live tilt-compensated, smoothed compass dial (`CustomPaint` + Kaaba indicator) | Core | Visualizes device heading vs Qibla direction smoothly | M | C-01, C-03 | In | Core Qibla UI |
| C-05 | Live guidance card (turn left/right + remaining degrees, facing Kaaba, place flat, low accuracy, waiting) | Expected | Gives clear actionable feedback in Arabic | S | C-04 | In | Prevents user confusion during alignment |
| C-06 | Haptic feedback on entering facing/warning states | Expected | Confirms alignment without staring at the dial | S | C-05, `VIBRATE` permission | In | Matches reference UX |
| C-07 | Loading skeleton (`AppSkeleton`) & background sensor pause/resume | Expected | Smooth UX and battery preservation | S | C-04 | In | Performance & UX standard |
| C-08 | Interactive 3-step Qibla help dialog (auto-shown once on first compass view + info button) | Expected | Reduces user confusion about holding phone flat and rotating | M | C-04, `LocalStorage` | In | Approved by owner |
| C-09 | Entry point from `HomeView` alongside Adhkar | Core | User needs a way to navigate to Qibla in `sana-flutter` | S | `home`, `app_router` | In | Owner chose Home alongside Adhkar |
| C-10 | Display distance to Kaaba (`km`) in the UI | Nice-to-have | `distanceKm` was computed in `muslim_app` entity but not displayed | S | C-03 | Out | Owner chose minimal UI without distance |
| C-11 | Manual city / cached last-known location fallback when GPS/permission is unavailable | Differentiator | Lets users see Qibla bearing even without live GPS | M | C-03 | Later | Deferred past v1; v1 guides user to settings |

## Implications
- **Permissions (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`)**: Requires runtime permission flow, rationale/steps UI before or after denial, and handling permanent denial via App Settings. (`geolocator` / `permission_handler`, Android `minSdk 24`)
- **Hardware sensors (`sensors_plus`)**: Magnetometer + accelerometer streams emit at high frequency; requires low-pass smoothing, UI text throttling (e.g. 300ms in `muslim_app`), and cancelling subscriptions when app is backgrounded or screen is closed.
- **New dependencies & `AndroidManifest.xml`**: `sana-flutter` currently has no location or sensor packages; adding `geolocator`, `sensors_plus`, and `permission_handler` (and manifest permissions) requires explicit owner approval per `AGENTS.md`.
- **Web local debug**: `sensors_plus` / `geolocator` behave differently or are unavailable on local Chrome debug; the unsupported/fallback state should handle this cleanly without crashing.

## Conflicts
| Conflict | Alternatives (trade-offs) | Recommended | Decision |
|---|---|---|---|
| Entry point: `muslim_app` placed Qibla in Settings (`SettingsQiblaSection`), but `sana-flutter` currently only has `HomeView` (no Settings screen yet) | 1) Add Qibla entry card/button in `HomeView` now; 2) Defer entry point until Settings exists; 3) Both Home now and Settings later | Option 1 (Home entry now) | Decided: Home entry alongside Adhkar |
| `flutter_svg` vs `CustomPaint`/icons: `muslim_app` used `flutter_svg` for some assets; `sana-flutter` doesn't have `flutter_svg` yet | 1) Check if `CompassKaabaIcon` needs `flutter_svg` or can use `flutter_islamic_icons` / `CustomPaint`; 2) Add `flutter_svg` if SVG assets are used | Option 1 unless SVG asset is required | Decided: Option 1 (prefer `flutter_islamic_icons` / `CustomPaint` without adding `flutter_svg` unless needed) |

## Platform differences
| Topic | Android | iOS | Web / Desktop | Choice (same / degrade / specific) |
|---|---|---|---|---|
| Location & Magnetometer | Full support (`ACCESS_FINE_LOCATION` + `sensors_plus`) | Not shipped | Local debug only; sensors may be absent | Degrade gracefully to unsupported/unavailable state on Web debug |

## Content, legal, privacy
- Kaaba coordinates (`21.4225° N, 39.8262° E`) and spherical bearing formula: standard geographic calculation; needs verification of formula & tolerance values (`facingDegrees: 6`, `tiltDegrees: 25.0`).
- Privacy / Google Play Data Safety: Location is used **locally on-device only** to compute Qibla direction and is never transmitted or stored remotely.

## Gap check
| # | Finding | Class | Proposed default | Resolution |
|---|---|---|---|---|
| 1 | `sana-flutter` has no `LocationService` in `core/services/` yet | Ask | Add a reusable `LocationService` in `core/services/location/` (so PrayerTimes/Adhan can reuse it later) | Approved by owner |
| 2 | `distanceKm` is calculated in `muslim_app`'s `QiblaEntity` but unused in UI | Ask | Omit from UI in v1 (keep UI clean like `muslim_app`) | Approved by owner |
| 3 | Fallback when location permission is denied | Ask | Show clear guided steps to enable permission/GPS (like `muslim_app`), no manual city picker in v1 | Approved by owner |
| 4 | All screen states covered: Loading (`AppSkeleton`), Permission rationale, Denied (app settings), Failed/GPS off (location settings), Unsupported (no magnetometer), Compass (waiting/not-flat/low-accuracy/turn/facing) | Note | All states from reference implementation mapped | Covered |
| 5 | Accessibility, RTL, Dark/Light mode, text scale up to 2.0x, `shouldReduceMotion` | Note | Required by `ui.md` and `project.md` | Covered |
| 6 | Entry widget layout in `HomeView` alongside Adhkar | Assume | A compact Qibla entry card/section in `HomeView` composed by `app_router` (similar to `SettingsQiblaSection` style) | Pending confirmation |

## Questions
1. **نقطة الدخول لشاشة القبلة:** في `sana-flutter` حالياً لا توجد شاشة إعدادات بعد؛ هل نضع مدخل القبلة في الشاشة الرئيسية (`HomeView`)؟ *(الافتراضي الموصى به: نعم، في الشاشة الرئيسية)*
2. **الحزم الجديدة والأذونات:** لإعادة بناء الميزة نحتاج لإضافة `geolocator` و`sensors_plus` و`permission_handler` وأذونات الموقع في `AndroidManifest.xml`. هل توافق على إضافتها في مرحلة التنفيذ (وبناء `LocationService` مشترك في `core/services/` لتستفيد منه مواقيت الصلاة لاحقاً)؟ *(الافتراضي الموصى به: نعم)*
3. **عرض المسافة إلى الكعبة (`distanceKm`):** في المشروع السابق كانت المسافة تُحسب في الـ Entity لكنها غير معروضة في الواجهة. هل نعرضها في الواجهة أم نبقيها بسيطة مثل التصميم السابق؟ *(الافتراضي الموصى به: بدون عرض المسافة في الواجهة — مثل السابق)*
4. **البديل اليدوي عند رفض الموقع:** هل نكتفي بشاشة الإرشاد لفتح الإعدادات عند رفض إذن الموقع (مثل `muslim_app`)، أم نضيف اختيار مدينة يدوياً في v1؟ *(الافتراضي الموصى به: الاكتفاء بشاشة الإرشاد في v1 وتأجيل اختيار المدينة لـ Later)*
5. **دليل الإرشادات (`QiblaHelpDialog`):** في المشروع السابق كان يظهر تلقائياً في أول زيارة للبوصلة مع زر `?` في الأعلى. هل نبقي نفس السلوك؟ *(الافتراضي الموصى به: نعم)*
