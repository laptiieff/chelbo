# Chelbo

A native macOS app for recurring reminders. Create notifications with an interval in minutes, attach them to a session, and press **Start**: each one repeats until you press **Stop** or quit the app.

<img src="docs/screenshot.png" alt="Chelbo window: a session with two attached notifications and a Start button, above the list of saved notifications" width="900">

## Features

- Create, edit and delete notifications (title, message, interval of 1–10,080 minutes), stored on your Mac.
- Start and stop a session; notifications in a running session are locked.
- **Test** shows any notification immediately so you can preview it.
- Up to 64 notifications per session (the macOS limit), with a notice above 60.

Built with SwiftUI, SwiftData and UserNotifications.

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
- [ ] Review sandbox entitlements (network, file access) for the app's actual needs.
