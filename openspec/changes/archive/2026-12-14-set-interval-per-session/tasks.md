# Tasks

## 1. Upgrade baseline

- [x] 1.1 Before editing code, run the current app and create notifications with distinct intervals in two sessions (one shared, one unattached), quit, and copy its store aside; verify the copy exists and record the values to check in 5.2

## 2. Model and session rules

- [x] 2.1 Add `SessionEntry` with cascade relationships from both owners, register it in `ChelboApp`, previews and test containers, mark the old interval and link as migration-only, and verify `PersistenceTests` cover per-session intervals and that deleting a session or notification removes its entries
- [x] 2.2 Move the interval out of `NotificationDraft` into a shared interval validator, and verify draft tests cover name validation and the 1 and 10080 boundaries
- [x] 2.3 Update `SessionController` (create, duplicate, attach, detach, delete, change interval, capacity, start) to work on entries, and verify `SessionControllerTests` cover: two sessions scheduling one notification at different intervals, invalid intervals refused, a second attachment refused, duplicate keeping the interval, and interval change refused in a running session but allowed in another

## 3. Upgrade conversion

- [x] 3.1 Add the run-once conversion after `SessionCarryOver` in `ChelboApp`, and verify tests cover a shared notification, an unattached one, the single-session upgrade path, and a second run leaving later edits alone

## 4. Views

- [x] 4.1 Show the message under the name in the session row and the table's Name cell (nothing when empty, full text on hover), remove the Repeats column and list intervals in Sessions; verify in the running app with a long, a multi-line and an empty message
- [x] 4.2 Show the interval field in the create sheet only when the target session can take the notification, and remove it from editing; verify creating from a session, from All Notifications, and with ⌘N while the viewed session runs
- [x] 4.3 Add the interval sheet and use it from Add to Session and from a new Change Interval… menu item; verify single and multiple selection, a partly attached selection, cancelling, and the disabled states during a run
- [x] 4.4 Update the countdown, counts and sidebar to read from entries, and verify in the running app that two sessions count down the same notification at their own intervals
- [x] 4.5 Update the feature list in `README.md`; verify it no longer says the interval belongs to a notification

## 5. Integration

- [x] 5.1 Run `xcodebuild test -project Chelbo.xcodeproj -scheme Chelbo -destination 'platform=macOS'` and verify it passes with no new warnings
- [x] 5.2 Launch the new build on the store prepared in 1.1 and verify every attachment and interval matches, then relaunch and verify nothing changed
