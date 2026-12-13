# Proposal

## Why

The mockups in `new-design/` replace the single stacked screen with a sidebar-based window that shows each session on its own, adds live progress while a session runs, and gives the notification library a table of its own. The current window can do none of this.

## What Changes

Features in the new design that the current version lacks:

| # | Feature | Mockup |
|---|---------|--------|
| 1 | Sidebar with "All Notifications" and a list of sessions, each with a notification count, and a `+` to add a session; the sidebar can be hidden | 01 |
| 2 | Running session marked with a play glyph in the sidebar in place of its count | 02 |
| 3 | Window header with the session name, a title menu, and a subtitle ("2 notifications", "No notifications", "Running for 27:18") | 01, 02, 05 |
| 4 | Time the session has been running | 02 |
| 5 | "Next in MM:SS" countdown and progress bar on each notification of the running session | 02 |
| 6 | Per-notification `…` menu | 01, 02 |
| 7 | Footer text explaining that notifications repeat until Stop or quit | 01, 06 |
| 8 | `+` creates a notification directly in the session being viewed | 03 |
| 9 | Empty-session state with an "Add Notification…" button | 05 |
| 10 | "All Notifications" table with Name, Repeats and Sessions columns | 04 |
| 11 | Duplicate a notification (⌘D) | 04 |
| 12 | "Add to Session" submenu in the notification context menu | 04 |
| 13 | Redesigned New/Edit sheet: "Name" instead of "Title", "Send Test", "Add" | 03 |

Restyled rather than new: the large Start/Stop button, context-menu wording ("Send Test Notification", "Edit…"), and the light appearance (06), which follows the system as today.

- **BREAKING** (UI only): the stacked session section, the per-row "Test" and "Add to Session/Remove" buttons, the session picker, and the toolbar Edit and Delete buttons are removed. Their actions move to the sidebar, the `…` and context menus, and the title menu.
- The optional Message field stays, although the mockup of the sheet omits it.
- `+` is disabled while the session being viewed is running; the lock rule is unchanged.
- Behavior with no mockup is kept: permission-denied notice, 64-notification cap notice, scheduling errors, and Stop from anywhere while a session runs.

## Capabilities

### New Capabilities

- `main-window`: Sidebar navigation, the session view, the All Notifications table, and the notification menus.
- `session-progress`: What the user sees about a running session over time: elapsed time, next delivery, and progress.

### Modified Capabilities

- `interval-notifications`: creating, listing, deleting, attaching and testing move to the new screens; duplicating is added.
- `notification-sessions`: sessions are created and selected in the sidebar instead of the session section.

## Impact

- `Chelbo/Views/`: `ContentView` and `SessionSection` are largely rewritten; `NotificationRow`, `NotificationFormView` and `NotificationCommands` change.
- `Chelbo/Services/SessionController.swift`: records when the session started; adds create-into-session and duplicate.
- `Chelbo/ChelboApp.swift`: default window size.
- `ChelboTests/`, `README.md`, `docs/screenshot.png`.
- No data model change, no migration, no new dependency.
