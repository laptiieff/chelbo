# Proposal

## Why

Chelbo has a single session, so switching between contexts (deep work, stretching, cooking) means detaching and re-attaching notifications every time. Named sessions let the user set up each context once and pick which one to start.

## What Changes

- The user can create, rename, and delete any number of sessions, each identified by a unique name.
- Each session keeps its own set of attached notifications. Notifications stay in one shared list, and the same notification can be attached to several sessions.
- The user selects a session in the session section; attach, detach, and Start act on the selected session.
- At most one session runs at a time. While it runs, other sessions can be viewed and edited, but none can be started.
- Locking during a run applies to the running session's membership and notifications only; the running session cannot be deleted.
- The 64-notification cap and the info block above 60 apply per session.
- Notifications attached to today's single session are moved, on first launch after the update, into a session named "Session".

Out of scope: running sessions concurrently, switching directly from one running session to another, per-session intervals or copies of a notification, duplicating or reordering sessions, import/export.

## Capabilities

### New Capabilities
- `notification-sessions`: managing named sessions (create, unique naming, rename, delete, selection, carry-over of the previous single session).

### Modified Capabilities
- `interval-notifications`: attaching, starting, stopping, locking, persistence, deletion, and the cap now refer to one of several sessions instead of the single session.

## Impact

- Models: new SwiftData session model; many-to-many relationship with `IntervalNotification`; existing store is migrated in place.
- `SessionController`: tracks which session is running; rules and attach/detach take a session.
- Views: `ContentView`, `SessionSection`, `NotificationRow`, `NotificationCommands`, and a new session name sheet.
- Tests: controller and persistence tests; README feature list.
- No new dependencies, entitlements, or changes to the notification scheduling protocol.
