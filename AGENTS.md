# AGENTS.md

Rules for coding agents (Claude Code, Codex, Cursor, etc.) working in this repository.

**Before touching the code, read [docs/TECHNICAL.md](docs/TECHNICAL.md)**: structure and file map, protocol, technical decisions and App Group data. What the app does for the user is in the [README](README.md).

## Context

Personal iOS app (SwiftUI), signed with a free Apple ID, not meant for the App Store. It controls ELK-BLEDOM LED strips and has a widget that also shows up on CarPlay.

## Build and validation

```bash
xcodebuild -project LedController.xcodeproj -scheme LedController \
  -destination 'generic/platform=iOS' -allowProvisioningUpdates build
```

- The build needs `Config/Local.xcconfig` with `DEVELOPMENT_TEAM` and `BUNDLE_ID_PREFIX` (template: `Local.xcconfig.example`).
- The simulator has no Bluetooth: you can build and see the screens, but real testing happens on an iPhone with the strips.
- There are no automated tests. Run the build and report the result; the user validates on the iPhone.
- The project uses the **new Xcode 27 format** (`LedController.xcodeproj/project.xcproj`, JSON) with synchronized folders: a new `.swift` file in `LedController/`, `LedWidget/` or `Shared/` joins the target automatically. Prefer making structural changes (targets, capabilities) in the Xcode UI; if you edit the JSON, validate with `xcodebuild -list`.

## Don't

- Don't add the CarPlay framework or `com.apple.developer.carplay-*` entitlements. CarPlay is served by the widget only.
- Don't hardcode Team ID, Bundle ID or App Group in code or in the project. They come from `Config/Local.xcconfig`.
- Don't use personal names in placeholders or examples (vehicle make/model, the user's strip names).
- Don't bring back the variant that applies colors in the widget process (discarded; see docs/TECHNICAL.md).
- Don't revert the technical decisions in docs/TECHNICAL.md without agreeing with the user.

## Code conventions

- **No comments**, not even `// MARK:`. Code explains itself through names; the "why" goes in docs/TECHNICAL.md.
- **One type per file**, named after the type (`Type.swift`; extensions in `Type+Topic.swift`). Exception: `LedManager`'s delegate extensions stay in `LedManager.swift` because they need its `private` members.
- **No logging.** For troubleshooting, add a `Logger` (subsystem `LedController`) temporarily and remove it afterwards.
- Edit screens use `EditSheet`. Repeated patterns become abstractions early (from 2 usages).
- Swift with `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` in the app, SwiftUI and `@Observable`.
- UI text in Portuguese. Documentation in English.

## Workflow

- Agree with the user before implementing something new or making a decision the documentation doesn't settle.
- Work in steps: the user validates each one on the iPhone before the next.
- When behavior, structure or decisions change, update docs/TECHNICAL.md (and the README if something user-facing changes).
