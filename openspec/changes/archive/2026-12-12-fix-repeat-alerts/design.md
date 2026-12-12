# Design

## Context

Each attached notification is one repeating `UNTimeIntervalNotificationTrigger` request whose identifier is the model id. Every delivery therefore shares that identifier. A session only exists while the app runs, so the app can tidy delivered notifications for its whole duration.

## Goals / Non-Goals

**Goals:**
- Every repeat alerts, with the smallest change to the existing scheduling.

**Non-Goals:**
- Replacing system scheduling, changing the cap rules, or clearing delivered notifications on Stop.

## Decisions

- **Remove before the next repeat.** A delivered session notification is removed once its age reaches `interval - 10 s`. It stays readable in Notification Center for nearly the whole interval. The minimum interval of 60 s leaves at least 50 s.
- **Loop in `SessionController`.** While running, a task checks every 5 s; `stop()` cancels it. The check is a method taking the current time, so tests need no waiting.
- **Scheduler protocol** gains `delivered() async -> [(id, date)]` and `removeDelivered(ids:)`, backed by `getDeliveredNotifications` and `removeDeliveredNotifications(withIdentifiers:)`.
- **Start** removes delivered entries for the attached ids before scheduling.
- **App Nap:** hold `ProcessInfo.beginActivity(.userInitiatedAllowingIdleSystemSleep)` while running so the loop is not throttled; end it on stop. The Mac may still sleep.
- **Alternatives:** the app timing and posting every delivery with a fresh identifier (larger change, removes the reason for the cap block); queueing many one-off requests (consumes the 64 limit).

## Risks / Trade-offs

- [Programmatic removal may not behave like the manual clearing that was tested] → Verify at least three consecutive repeats without touching Notification Center before calling it done.
- [After system sleep, a repeat can fire before the loop removes the old entry and be silent] → The loop removes it on the next check, so the following repeat alerts.
- [Persistent "Alerts" style banners disappear about 10 s before the next one] → Accepted.
