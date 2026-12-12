# Chelbo

A native macOS app built with SwiftUI and SwiftData.

## Requirements

- macOS 26+ deployment target
- Xcode 27 / Swift 6.4 (Swift 6 language mode, `MainActor` default isolation)

## Develop

Open `Chelbo.xcodeproj` and run the **Chelbo** scheme, or from the terminal:

```bash
xcodebuild test -project Chelbo.xcodeproj -scheme Chelbo -destination 'platform=macOS'
```

Source folders (`Chelbo/`, `ChelboTests/`) are synchronized with the Xcode project: add files on disk and they're picked up automatically.

## ToDo

- [ ] Set your **Team** under Signing & Capabilities (currently ad-hoc signed).
- [ ] Add an app icon to `Chelbo/Assets.xcassets/AppIcon.appiconset`.
- [ ] Replace the placeholder `Item` model and sidebar/detail views with the real domain model and screens.
- [ ] Review sandbox entitlements (network, file access) for the app's actual needs.
