# Technical documentation

How LedController works internally. To install and use it, see the [README](../README.md). For coding agent rules, see [AGENTS.md](../AGENTS.md).

UI labels quoted below are in Portuguese, as they appear in the app.

## Structure

| Folder | Contents |
|---|---|
| `LedController/` | App target |
| `LedWidget/` | `LedWidgetExtension` target |
| `Shared/` | Compiled into **both** targets: protocol, model, Bluetooth, App Intents and widget state |
| `Config/` | `Base.xcconfig`, `Local.xcconfig` (not in git), the app's extra Info.plist and entitlements |

### File map

| File(s) | Role |
|---|---|
| `Shared/LedCommand.swift` | Protocol bytes (color, brightness, on, off) |
| `Shared/RGB.swift`, `StripSettings.swift`, `KnownStrip.swift`, `DiscoveredStrip.swift`, `StripGroup.swift`, `LedTarget.swift`, `LedChange.swift` | Model |
| `Shared/LedStorage.swift` | JSON read/write in the App Group |
| `Shared/LedManager.swift` | `@Observable` singleton with CoreBluetooth (and its delegates), strips, groups, per-strip state, palettes and command sending |
| `Shared/WidgetState.swift`, `NamedTarget.swift` | Global 3 recent colors and the widget's selected target |
| `Shared/LedActionIntent.swift` | Applies a color from the widget (runs in the app process) |
| `Shared/SelectWidgetTargetIntent.swift` | Widget arrows |
| `Shared/RGB+Color.swift` | Conversions between `RGB`, `Color` and hue |
| `Shared/ColorSwatch.swift` | Color circle with border (palette and widget) |
| `Shared/Array+Recent.swift` | `pushingFront(_:limit:)`: the single "most recent first, no duplicates, capped" rule (palette and widget recents) |
| `Shared/String+Trimmed.swift` | `trimmed`, used to validate names |
| `LedController/ContentView.swift` + `PendingStripRow`, `StripRow`, `PowerButton` | Home screen ("Meus Dispositivos") |
| `LedController/TargetDetailView.swift` + `ColorWheel`, `RGBSliders`, `BrightnessBar`, `StripRenameView` | Strip or group control screen |
| `LedController/DeviceSearchView.swift` | Nearby strip search ("Adicionar Dispositivo") |
| `LedController/GroupFormView.swift` | Create and edit a group |
| `LedController/EditSheet.swift` | Standard container for edit screens (Form + Cancel/Save) |
| `LedController/Theme.swift`, `View+Theme.swift` | Colors and card style |
| `LedWidget/LedWidget.swift` + `LedTimelineProvider`, `LedEntry`, `LedWidgetEntryView` | Widget |

## ELK-BLEDOM protocol

The service is `FFF0`, and writes go to the `FFF3` characteristic (write without response).

| Command | Bytes |
|---|---|
| RGB color | `7E 00 05 03 RR GG BB 00 EF` |
| On | `7E 00 04 F0 00 01 FF 00 EF` |
| Off | `7E 00 04 00 00 00 FF 00 EF` |
| Brightness | `7E 00 01 BB 00 00 00 00 EF` (BB = 0–100) |

## Technical decisions

Don't revert these without agreeing with the user.

### CarPlay
- A "real" CarPlay app needs an Apple entitlement (Driving task category), which isn't available here. CarPlay is served **only by the** `systemSmall` **widget**, which shows up on the CarPlay Dashboard without an entitlement and works with a free Apple ID.

### Identifiers
- Bundle IDs = `$(BUNDLE_ID_PREFIX).LedController…` and App Group = `$(APP_GROUP_ID)`, defined in `Config/Local.xcconfig` (not in git). The App Group is read at runtime from the `AppGroupID` Info.plist key.

### Bluetooth and widget
- **Unfiltered scan + name filter (`ELK-BLED…`).** The strips don't advertise the `FFF0` service; it only shows up after connecting.
- **IDs remembered in the App Group.** In the background iOS ignores unfiltered scans, so the app reconnects via `retrievePeripherals(withIdentifiers:)`.
- **The widget uses a `LiveActivityIntent` (`LedActionIntent`).** `perform()` runs in the **app** process, woken in the background with `UIBackgroundModes = bluetooth-central`. The ~1–2 s delay comes from iOS and is an accepted trade-off.
- **Applying colors in the widget process was tested and discarded** (it only worked with the app open in the background). The code was removed; it lives in git history (`LedWidgetActionIntent`).
- **Widget arrows use a plain `AppIntent` (`SelectWidgetTargetIntent`).** They only store the target in the App Group, with no Bluetooth, so they run in the widget process and are instant.

### Strips and connection
- **New strips need confirmation.** Scanning is automatic, but an unknown strip shows up under "Novas fitas encontradas" with "Conectar" / "Não conectar". Declining stores its ID in `dismissedStripIDs` and the strip isn't offered again on its own; only via "+" → "Adicionar Dispositivo".
- **Removing a strip** (swipe) also marks it as dismissed and removes it from groups.
- **Connection toggle (`KnownStrip.isEnabled`).** Off = disconnect and don't reconnect. Disabled strips are ignored by groups and by the widget (`stripIDs(for:)` filters them out).

### Groups and state
- **A group applies only what changed.** `LedChange` has optional fields (color, brightness, power); the group sends only the ones set and each strip keeps the rest. E.g. changing the group color keeps each strip's brightness (5% on one, 50% on the other).
- **Group state** (`StripGroup.settings`) holds the last value applied through the group (brightness starts at 100%). The per-strip bars show each strip's actual value.

### Color, brightness and history
- **Brightness applies live** while dragging the bar.
- **The color wheel and RGB sliders apply only on release.** The original app had a bug with its wheel; if it shows up here, the planned alternative is a confirm button.
- **Per strip/group palette:** the last 5 colors chosen with the wheel or sliders for that target, with no "+" button. Tapping a palette color does **not** reorder the palette. A color chosen on a group goes only into the group's palette.
- **Widget recents:** the last 3 colors chosen in the app, globally (wheel, sliders and palette). Applying a color from the widget does **not** change the order.

### Visual
- UI reference: the **Lotus Lamp X** app. Solid system background (black in dark mode, white in light mode), rounded cards. The widget uses the default system background.
- Out of scope: music, microphone, scenes, timer, photo background and Lotus's wheel type selector.

## App Group data (`LedStorage`)

| Key | Contents |
|---|---|
| `knownStrips` | `[KnownStrip]` (id, name, `isEnabled`) |
| `stripSettings` | `[UUID: StripSettings]` (color, brightness, power per strip) |
| `stripGroups` | `[StripGroup]` |
| `dismissedStripIDs` | Declined or removed strips |
| `palettes` | `[LedTarget.rawValue: [RGB]]` (up to 5 per target) |
| `recentColors` | `[RGB]` (up to 3, global) |
| `widgetTarget` | `LedTarget` selected in the widget |

`LedTarget.rawValue` is `strip:<UUID>` or `group:<UUID>`. The legacy keys `knownStripIDs` and `stripNames` are read only once, to migrate into `knownStrips`.
