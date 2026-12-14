# Chelbo

A native macOS app for recurring reminders. Create notifications, add them to named sessions with an interval in minutes, choose a session in the sidebar, and press **Start**: each of its notifications repeats until you press **Stop** or quit the app.

<img src="docs/screenshot.png" alt="Chelbo window: a sidebar with All Notifications and two sessions, and the Ride session with two notifications, their messages and intervals, and a Start button" width="900">

## Features

- Create, edit, duplicate and delete notifications (name and optional message), stored on your Mac.
- Keep any number of sessions with unique names; a notification can belong to several of them, repeating at its own interval (1–10,080 minutes) in each.
- A sidebar for switching between sessions and **All Notifications**, a table showing which sessions use each notification.
- Start and stop one session at a time; the running session and its notifications are locked.
- While a session runs, see how long it has been going and when each notification is due next.
- **Send Test** shows any notification immediately so you can preview it.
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
- [ ] Review sandbox entitlements (network, file access) for the app's actual needs.
