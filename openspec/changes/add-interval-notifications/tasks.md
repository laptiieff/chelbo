# Tasks

## 1. Model and validation

- [ ] 1.1 Replace `Item` with the `IntervalNotification` SwiftData model (including `isAttached`), update `ChelboApp` container; verify the app builds
- [ ] 1.2 Add `NotificationDraft` with title/interval validation (1...10080); verify unit tests cover empty title, whitespace title, 0, 1, 10080, 10081 minutes
- [ ] 1.3 Replace `ItemTests` with persistence tests (insert, update, delete, newest-first order, `isAttached` survives refetch) using an in-memory container; verify `xcodebuild test` passes

## 2. Scheduler and session controller

- [ ] 2.1 Add `NotificationScheduling` protocol, `UNUserNotificationCenter` implementation (repeating time-interval trigger, id = model `id`, `cancelAll`, `presentNow` with nil trigger), and an in-memory fake; verify fake-based tests for schedule, cancelAll, and presentNow
- [ ] 2.2 Implement `SessionController` start/stop/attach/detach; verify tests: save/edit never schedule, Start schedules only attached, Stop cancels all, Start disabled when empty
- [ ] 2.3 Enforce the lock while running (detach/edit/delete of attached rejected, unattached allowed); verify tests for both cases
- [ ] 2.4 Implement the cap rules (refuse attach at 64, info visible only when attached count > 60); verify tests at 60, 61, 64 and an attempted 65th
- [ ] 2.5 Wire cancel-all on app termination and unconditional cancel-all at launch via an app delegate; verify a test with the fake and a manual quit-while-running check
- [ ] 2.6 Add the notification-center delegate for foreground presentation and permission handling (request on first Start/Test, denied state); verify a banner shows while Chelbo is frontmost and the denied state is reported by the fake in tests

## 3. Screen

- [ ] 3.1 Build the notification list with empty state, rows (title, "Every N min", attach toggle, Test button), toolbar "+" and ⌘N; verify via preview and manually that items appear newest first
- [ ] 3.2 Build the shared create/edit sheet with inline validation and a Test button using the unsaved draft; verify invalid input blocks saving, Test is disabled with an empty title, and Test shows a notification without saving
- [ ] 3.3 Build the top session section (attached list, Start/Stop, denied-permission banner with a System Settings button, cap info block); verify the info block is hidden at 60 and shown at 61 attached
- [ ] 3.4 Wire delete (context menu, toolbar, Delete key) and lock-state UI disabling; verify controls are disabled for attached items while running and Test still works
- [ ] 3.5 Remove the old `ContentView`/`ItemDetailView`/`ItemCommands` placeholders and unused Settings content; verify build has no warnings

## 4. Integration

- [ ] 4.1 Run end to end with a 1-minute notification: attach, Start, it repeats, Stop halts it, quitting while running halts it, relaunch shows no running session; verify and update the README ToDo
