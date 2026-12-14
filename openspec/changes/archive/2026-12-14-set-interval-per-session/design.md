# Design

## Context

`IntervalNotification` holds `intervalMinutes` and is linked to `NotificationSession` by a plain SwiftData many-to-many, which has nowhere to store a per-pair value. Upgrades so far use a lightweight schema change plus a run-once step in code at launch (`SessionCarryOver`). `SessionController` owns all attach, lock and scheduling rules; `ScheduledNotification` already carries its own interval, so the scheduling layer needs no change.

## Goals / Non-Goals

**Goals:**

- One interval per (session, notification) pair, with no data lost on upgrade.
- Rules stay in `SessionController`, testable with the fake scheduler.

**Non-Goals:**

- Attaching the same notification twice to one session.
- Attaching an existing notification from a session view (still done from All Notifications).
- Remembering or suggesting previously used intervals; the prompt starts at 15.
- Editing intervals from the All Notifications table.

## Decisions

**A join model, `SessionEntry(id, intervalMinutes, session, notification)`.** Both owners cascade-delete their entries. The controller enforces one entry per pair. It also removes entries from the owner's array as well as deleting them, so views update before a save, as `delete` does today.
*Alternative:* a `[UUID: Int]` dictionary on the session. No new entity, but it must be kept in step with the relationship by hand.

**Keep the old attributes as migration-only, and convert at launch.** `IntervalNotification.intervalMinutes` and the `notifications`/`sessions` relationship stay, marked like `isAttached`. A new step, run after `SessionCarryOver` (which keeps writing the old relationship), creates an entry per old link, clears the link and saves. Clearing makes it run once; a failure rolls back and retries next launch, as now.
*Alternative:* `VersionedSchema` with a custom `SchemaMigrationPlan`. Cleaner model afterwards, but it needs a frozen copy of the old models and the app has no versioned schema yet. Renaming the old properties is avoided for the same reason: it risks dropping their data.

**Separate the interval from `NotificationDraft`.** The draft becomes name and message. The range and its error message move to a small interval validator shared by the three places that ask for one: the create sheet, the attach prompt and Change Interval….

**One interval sheet for attaching and changing.** "Add to Session" items and "Change Interval…" hand a request up to the window, which presents the sheet, the same way `NotificationFormMode` does today. The create sheet shows its interval field only when `canAdd(to:)` is true for the target session.

**Show the message as a secondary line under the name**, single line with the full text on hover, in both the session row and the table's Name cell. Empty messages add no line.
*Alternative:* a separate Message column. It would not match the session rows and gets cramped at the minimum window width.

## Risks / Trade-offs

- [The conversion loses or duplicates attachments] → Unit tests seed the old fields and check the result, including a second run. Also verify by hand by upgrading a real store built with the current app.
- [The schema change does not open an existing store] → The same manual upgrade check, after copying the store aside.
- [Rollback: an older build does not know about entries and sees sessions as empty after conversion] → Accepted for a local, personal app; restore the copied store to go back.
- [Legacy properties linger in the model] → Documented as migration-only; remove with a versioned schema later.
