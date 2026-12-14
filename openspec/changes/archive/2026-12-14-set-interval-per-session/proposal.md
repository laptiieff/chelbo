# Proposal

## Why

The interval is part of a notification, so using the same reminder at a different pace in another session means duplicating it. Separately, a notification's message is only visible by opening it for editing, so notifications with similar names are hard to tell apart.

## What Changes

- **BREAKING**: A notification no longer has an interval of its own. It is a name and an optional message.
- The interval is entered each time a notification is attached to a session, and belongs to that attachment. The same notification can repeat every 20 minutes in one session and every 45 in another.
  - Choosing a session in "Add to Session" asks for the interval before attaching.
  - Creating a notification from a session view asks for the interval in the same sheet.
  - Creating a notification attached to no session asks for no interval.
- The interval of an attached notification can be changed from the session view, while that session is not running.
- All Notifications drops the "Repeats" column; its "Sessions" column shows each session's interval next to its name.
- The message is shown with the title wherever notifications are listed: session views and All Notifications.
- Existing data is kept: every current attachment gets the interval its notification had.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `interval-notifications`: the interval moves from the notification to its attachment to a session; creating, editing, attaching, duplicating, starting and locking change accordingly.
- `main-window`: session rows and the All Notifications table show the message; intervals are shown per session; menus gain interval entry and "Change Interval…".
- `notification-sessions`: existing attachments keep their intervals on upgrade.

## Impact

- Data model: a new stored attachment (session, notification, interval) replaces the direct session–notification link; existing stores are converted at launch.
- `Chelbo/Models`, `Chelbo/Services` (`SessionController`, carry-over), `Chelbo/Views`, and `ChelboApp.swift`.
- `ChelboTests`: tests that build notifications with intervals or assign `session.notifications` need updating.
- `README.md`: feature list.
- No new dependencies.
