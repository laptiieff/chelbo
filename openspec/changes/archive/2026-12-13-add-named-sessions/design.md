# Design

## Context

Membership in the single session is a `Bool` (`IntervalNotification.isAttached`). `SessionController` holds `isRunning`, derives the lock from `isRunning && isAttached`, and records the scheduled ids and intervals in `sessionIntervals`. The UI is one window: session section above the notification list. The store is on users' disks, so the model change must preserve data. See proposal.md for motivation and the specs for behavior.

## Goals / Non-Goals

**Goals:**
- Exactly one place decides which session runs, so "at most one" holds by construction.
- Existing data survives the model change.
- Name and lock rules are enforced in testable code, not only by disabled controls.

**Non-Goals:**
- Changes to `NotificationScheduling` or delivery behavior: only one session is ever scheduled, so `cancelAll()` and per-notification request identifiers stay correct.
- A second window or a sidebar layout.

## Decisions

- **Model:** new `@Model NotificationSession` (`id`, `name`, `createdAt`, `notifications`) with a many-to-many relationship to `IntervalNotification` (inverse `sessions`, delete rule nullify on both sides). Alternative: each notification belongs to one session; rejected because the existing list is a shared library and users would have to duplicate items. The relationship is unordered, so attached notifications keep the current newest-first order.
- **Name uniqueness:** a pure `SessionNameDraft` value type (trim, non-empty, case-insensitive comparison against other names, excluding the session being renamed), mirroring `NotificationDraft`. Alternative: `@Attribute(.unique)` on `name`; rejected because SwiftData resolves a collision by silently merging rows and compares case-sensitively.
- **Running state:** replace the stored `isRunning` with `runningSessionID: UUID?`; `isRunning` becomes computed. It stays in memory only. Alternative: a flag per session; rejected because it allows two running sessions and would persist state that must not survive launch.
- **Start guard:** `start(_ session:)` marks the session as starting before awaiting authorization; attach, detach, and delete of that session and Start of any other are refused until start finishes. This prevents the session changing under an open permission prompt.
- **Lock rules:** `canModify(notification)` is false when the id is in the scheduled set (`sessionIntervals`), so it does not depend on relationship state. `attach`, `detach`, and `deleteSession` check the target session against the running one. Deleting a notification removes it from each session's array before deleting it, so views update without waiting for a save.
- **Cap:** `attach` checks `session.notifications.count` against 64; `capInfo` is computed for the selected session.
- **Selection:** `ContentView` owns the selected session id, stored in `@AppStorage`. If it matches no session (first launch, deleted), fall back to the first by name. It is UI state, not part of the model.
- **UI:** the session section header gets a picker listing sessions by name (the running one marked), and a menu with New, Rename, and Delete (confirmed). New and Rename share a small name sheet with inline validation. Start/Stop stays on the right; while another session runs, the header shows "Running: <name>" with Stop, and no Start. With no sessions, the section shows an empty state with a New Session button. File menu gains New Session (⇧⌘N). Row attach buttons act on the selected session and are disabled when there is none or it is running.

## Risks / Trade-offs

- [Data loss on upgrade] → Additive schema change (lightweight migration) plus a one-time carry-over, tested against an in-memory store seeded with attached items.
- [Legacy `isAttached` stays in the model] → Accepted; documented as migration-only. It can be dropped later with a versioned schema.
- [Relationship changes on unsaved or uninserted objects can be lost] → Insert a session before attaching to it; cover with persistence tests that save and refetch.
- [Editing a shared notification affects every session that has it] → Intended with a shared library; the list shows one item per notification.

## Migration Plan

At launch, before the window shows data: fetch notifications with `isAttached == true`; if any, create a session "Session" (only if no session exists), attach them, set their `isAttached` to false, and save. Clearing the flag makes the step run once. `isAttached` is never written otherwise.

Rollback: the previous build does not know the session model and would show nothing attached; notifications themselves are kept. No data rollback is planned.
