# Proposal

## Why

Chelbo currently ships only a placeholder `Item` list. The first real feature is recurring reminders: the user defines notifications that appear on the Mac every N minutes, and runs them together as a session that they start and stop on demand, without relying on any external service.

## What Changes

- Add a screen to create notifications with a title, optional message, and a repeat interval in minutes. Saving a notification never schedules it.
- Persist notifications locally, and list all previously created ones on the same screen with edit and delete.
- Add a session section at the top of the screen where the user attaches created notifications. A **Start** button schedules every attached notification as a recurring macOS system notification; a **Stop** button cancels them all.
- Cancel all scheduled notifications when the app quits, so a session never outlives the app.
- While a session is running, its notifications cannot be paused, stopped, detached, edited, or deleted; only Stop releases them.
- Show a notification-cap info block only once more than 60 notifications are attached, and refuse to attach beyond the macOS limit of 64.
- Add a **Test** button in the create/edit form and on every list row that shows the notification immediately so the user can preview how it looks.
- Request notification permission when first needed (Start or Test) and explain clearly when it is denied.
- Replace the placeholder `Item` model and its sidebar/detail views with the new model and screen.

## Capabilities

### New Capabilities
- `interval-notifications`: Creating, listing, editing, deleting, and persisting user-defined notifications with a minute-based interval; running them as a start/stop session; previewing them with a test button.

### Modified Capabilities
<!-- None: no existing specs. -->

## Impact

- Code: `Chelbo/Models/Item.swift`, `Chelbo/Views/*`, `ChelboApp.swift`, `ChelboTests/ItemTests.swift` are replaced or reworked; new notification scheduler and session controller.
- Frameworks: adds `UserNotifications`; continues to use SwiftData for storage.
- System: prompts for notification permission (no sandbox entitlement needed).
- Out of scope: custom sounds, per-notification pause, active hours or quiet schedules, syncing across devices, menu-bar-only operation, a session surviving an app quit or relaunch.
