# Spec: Qibla

> **Status:** In progress
> **Created:** 2026-12-18
> **Note:** Extracted from the previous app's Qibla implementation and refined through the requirements workflow (`discovery.md`). Spec approved by the developer on 2026-12-18. All requirements start unchecked.

## Goal
Enable users to accurately find the Qibla direction from anywhere using their device's GPS coordinates and compass sensors, with clear live Arabic guidance, haptic feedback, and offline-first privacy.

**Domain layer for this feature:** yes (spherical Qibla bearing calculation, alignment/tilt tolerances, and location/compass sensor abstractions)

---

## Part 1: Entry, Hardware Check, and Location Permissions

### Home entry
- [ ] The home screen displays a simple Qibla entry card below the adhkar section.
- [ ] Tapping the Qibla entry card navigates to the Qibla screen, and tapping back returns to the home screen.

### Hardware & permissions flow
- [ ] Opening the Qibla screen checks magnetometer availability; if unavailable (including unsupported debug environments), the user sees a clear "compass not supported" state with a back button.
- [ ] While checking sensors, requesting permission, or fetching initial coordinates, the user sees a loading skeleton.
- [ ] If location permission is not yet granted (and not permanently denied), the user sees a rationale state with clear Arabic steps and an "Allow location" button.
- [ ] Tapping "Allow location" triggers the system location permission prompt; granting it immediately starts live Qibla tracking.
- [ ] If location permission is denied or permanently denied, the user sees a guided denied state explaining how to enable location in app settings, with an "Open settings" button.
- [ ] If location services (GPS) are disabled or coordinates cannot be obtained, the user sees a location-unavailable state with steps and an "Open location settings" button.
- [ ] When the user returns to the app from system settings, the Qibla screen automatically re-checks location permission and starts tracking if granted.

---

## Part 2: Live Compass, Guidance, and Help

### Compass & calculation
- [ ] The app calculates the Qibla bearing locally from the user's current coordinates (no network call) and updates the bearing if the user's location changes.
- [ ] The compass dial rotates smoothly using tilt-compensated magnetometer and accelerometer readings, with a Kaaba indicator pointing to the Qibla direction.
- [ ] Before the first compass reading arrives, the user sees a "waiting for compass reading" guidance state without displaying a misleading `0°` offset.

### Guidance card & haptics
- [ ] A live guidance card above the compass shows whether to turn right or left along with the remaining degrees to face the Qibla.
- [ ] When the device is tilted beyond the flat threshold (`25°`), the guidance card prompts the user to place the phone on a flat surface.
- [ ] When magnetic interference causes low sensor accuracy, the guidance card warns of low compass accuracy and advises moving away from metal/magnetic sources or calibrating.
- [ ] When the device is flat, accuracy is normal, and heading is within the facing tolerance (`±3°`), the guidance card and compass highlight the aligned state ("You are facing the Qibla").
- [ ] Entering the aligned state or an error/warning state (tilt/low accuracy) triggers a distinct light haptic feedback.

### Lifecycle & battery
- [ ] Leaving the Qibla screen or sending the app to the background pauses compass and location streams; returning to the foreground resumes them.

### Help dialog (removed by developer on 2026-12-18)
- ~~On the very first time the user reaches the active compass view, an interactive 3-step Qibla help dialog opens automatically once.~~ *(Removed per developer feedback during device verification).*
- ~~An info button in the Qibla screen header lets the user reopen the 3-step Qibla help dialog at any time.~~ *(Removed per developer feedback).*

---

## Part 3: Shared Behavior (Accessibility, Theme, and Localization)
- [ ] All visible text uses Arabic (`ar`) localization strings and directional layout (`RTL`), holding up cleanly at text scales up to `2.0x` without clipping or overflow.
- [ ] The screen supports both light and dark themes using project color and typography tokens.
- [ ] The compass dial exposes a meaningful semantic label for screen readers while excluding decorative tick marks.
- [ ] Compass and help dialog animations respect the system's reduce-motion setting.

---

## Part 4: Quality assurance
- [ ] Cubits, repositories, use cases, and Qibla bearing calculation are covered by unit tests.
- [ ] Every view state (loading, permission rationale, denied, location unavailable, unsupported, and active compass states) has a widget test.
- [ ] Integration tests cover the key Qibla flows (mocked sensor/location streams).
- [ ] Verified across supported screen sizes, orientations, and text scale (`0.8x` to `2.0x`), including the help dialog.
- [ ] Verified animation and motion, including dial rotation smoothing and reduce-motion behavior.
- [ ] Screenshots captured for every view and state, stored under `screenshots/qibla/`.
- [ ] Feature README and related docs reviewed before closing.

---

## Out of Scope
Decided by the developer; not part of this spec for now.
- Displaying distance to Kaaba (`km`) in the UI (`C-10` — keep UI minimal).
- Interactive 3-step Qibla help dialog (`C-08` — removed per developer decision on 2026-12-18).
- Manual city picker or cached last-known location fallback (`C-11` — deferred to `docs/backlog.md` for post-v1).

## Open Questions
None (all resolved by developer on 2026-12-18: Goal confirmed, Qibla entry placed as a simple card below Adhkar in `HomeView`, and `geolocator` / `sensors_plus` / `permission_handler` + Android permissions + shared `LocationService` approved).
