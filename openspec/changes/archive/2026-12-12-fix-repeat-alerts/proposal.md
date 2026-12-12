# Proposal

## Why

In a running session each notification alerts only once. The next repeat reuses the same system identifier, so while the previous one is still in Notification Center it is replaced without a new banner. Confirmed by testing: after clearing the delivered notification, the next repeat appears again. This breaks the existing requirement that a notification is shown every interval.

## What Changes

- While a session runs, Chelbo removes each delivered session notification from Notification Center shortly before its next repeat is due, so every repeat alerts.
- Leftover delivered notifications from an earlier session are removed on Start, so the first delivery alerts too.
- Scheduling, the 64 limit, the cap info block, Stop, quit, and Test are unchanged.

## Capabilities

### New Capabilities
<!-- None. -->

### Modified Capabilities
- `interval-notifications`: "Start a session" now states that every repeat alerts even if the earlier one was not dismissed.

## Impact

- Code: `NotificationScheduling` and `UserNotificationScheduler` (read and remove delivered notifications), `SessionController` (session-long cleanup loop), tests and the fake scheduler.
- No new frameworks, data model changes, or permissions.
