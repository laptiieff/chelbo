# Tasks

Verify with `xcodebuild test -project Chelbo.xcodeproj -scheme Chelbo -destination 'platform=macOS'`. Groups 1–3 change shared interfaces, so the build is only expected to pass again from the end of 3.1.

## 1. Model and migration

- [x] 1.1 Add `NotificationSession` with the many-to-many relationship, register it in the app's and tests' model containers, and mark `isAttached` as migration-only; verify persistence tests show membership in two sessions surviving save and refetch, and deleting a session or a notification leaving the other side intact
- [x] 1.2 Add `SessionNameDraft` validation; verify unit tests cover empty, whitespace, duplicate ignoring case and whitespace, and case-only rename
- [x] 1.3 Add the one-time carry-over and call it at launch; verify tests cover attached items moved into "Session", nothing attached creating no session, and a second run not recreating a deleted session

## 2. Session controller

- [x] 2.1 Track the running/starting session and change `start`, `stop`, `canModify`, `attach`, `detach`, `delete`, and `capInfo` to work with sessions; verify updated tests cover one-at-a-time, only the chosen session scheduled, edits to other sessions during a run, changes refused while starting, and the per-session cap
- [x] 2.2 Add create, rename, and delete session operations; verify tests cover invalid names refused, rename of the running session allowed, and delete of it refused

## 3. UI

- [x] 3.1 Add selection state to `ContentView` with fallback and persistence, and point `SessionSection` and `NotificationRow` at the selected session; verify the build and all tests pass and, in the app, switching sessions updates attached items and row buttons and survives relaunch
- [x] 3.2 Add the session picker, management menu, name sheet, delete confirmation, empty state, running-elsewhere header, and ⇧⌘N command; verify each scenario in `specs/notification-sessions/spec.md` in the app
- [x] 3.3 Update the README feature list and description for named sessions; verify it matches the app (note that `docs/screenshot.png` needs retaking)

## 4. Integration check

- [x] 4.1 Upgrade a store created by the current build and verify attached notifications appear in "Session"
- [x] 4.2 With two sessions of 1-minute notifications, start one, edit the other, stop, and start the other; verify only the running session's notifications are delivered
