# LedController

iOS app to control generic Bluetooth LED strips (the **ELK-BLEDOM** family, used by the *Lotus Lantern* / *Lotus Lamp X* apps), with a widget that works on **CarPlay**. The UI follows Lotus Lamp X, limited to color and brightness.

## Features

- **Strips:** finds `ELK-BLED…` strips automatically and asks whether to connect each new one. The "+" button searches for nearby strips. Each strip has a connection toggle and a power button, and can be renamed or removed (swipe).
- **Groups:** create, edit and remove. A change made to a group sends only what changed; everything else on each strip is kept (e.g. changing the color keeps each strip's own brightness).
- **Control:** color wheel and RGB sliders, a palette with the last 5 colors of that strip or group, a brightness bar and power. A group has an overall brightness bar plus one per strip.
- **Widget:** the last 3 colors chosen in the app and `← target →` to pick the strip or group. Works with the app closed, with the iPhone locked and on CarPlay (with a ~1–2 s delay).

The app UI is in Portuguese.

## Requirements

- Xcode 27+
- iPhone with iOS 27.2+ (the simulator has no Bluetooth)
- Apple ID (a free account is enough; in that case the install expires every 7 days)

## Getting started

1. Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` (ignored by git) and fill in:
   - `DEVELOPMENT_TEAM`: your Team ID (Xcode → Settings → Accounts, or Membership on the Apple Developer site)
   - `BUNDLE_ID_PREFIX`: your own prefix, e.g. `com.yourname`. Bundle IDs and the App Group are derived from it.
2. Open `LedController.xcodeproj`.
3. In **Signing & Capabilities**, check that the Team is set on both targets.
4. Connect the iPhone, select the **LedController** scheme and press ▶️.
5. Open the app near the strips and tap **Conectar** on each strip found (or use "+" → Adicionar Dispositivo).
6. Add the **Fitas de LED** widget to the Home Screen and/or CarPlay (Settings → General → CarPlay → [car] → Widgets).

## Technical documentation

Code structure, the ELK-BLEDOM protocol, technical decisions and stored data: [docs/TECHNICAL.md](docs/TECHNICAL.md).
