# Design

## Context

The app is a SwiftUI + SwiftData macOS app (macOS 26+, Swift 6, default `MainActor` isolation, sandboxed). It has a placeholder `Item` model and a sidebar/detail `ContentView`. See proposal.md for motivation and the spec for behavior.

## Goals / Non-Goals

**Goals:**
- Delivery uses the system's own scheduling while the app runs; the session lifecycle is explicit and fully cleaned up on stop and quit.
- Scheduling and session logic are testable without the real notification center.

**Non-Goals:**
- Background helper, login item, or menu-bar agent; sessions that survive quit.
- Sounds, notification actions, per-notification pause.

## Decisions

- **Model:** replace `Item` with a SwiftData `@Model` `IntervalNotification` (`id: UUID`, `title`, `message`, `intervalMinutes: Int`, `createdAt`, `isAttached: Bool`). `isAttached` persists session membership; running state is in memory only. Alternative: separate `Session` entity; rejected as unneeded for a single session.
- **Delivery:** `UNUserNotificationCenter` with a repeating `UNTimeIntervalNotificationTrigger` (`minutes * 60`, `repeats: true`; the 1-minute floor satisfies the 60 s minimum). Request identifier is the model `id`. Alternative: in-app `Timer`; rejected because system delivery is more reliable and shows native banners.
- **Scheduler service:** `NotificationScheduling` protocol (`requestAuthorization`, `authorizationStatus`, `schedule(_:)`, `cancelAll()`, `presentNow(title:message:)`) with a `UNUserNotificationCenter` implementation and an in-memory fake for tests.
- **Session controller:** an `@Observable` `SessionController` owns `isRunning`, `start(_:)`, `stop()`, the attach cap checks, and the derived values for the cap info block. Views bind to it; saving, editing, and deleting never call the scheduler.
- **Lock rules:** while `isRunning`, the UI disables detach/edit/delete for attached notifications, and the controller also rejects those operations so the rule does not depend on the UI alone.
- **Quit and cleanup:** call `stop()` from the app-termination callback (`NSApplicationDelegateAdaptor` `applicationWillTerminate`). At launch, cancel all pending requests unconditionally since no session survives relaunch; this also covers crash or force-quit.
- **Cap rule:** limit constant 64, info threshold 60. Attach is refused at 64; the info block is shown when attached count is greater than 60 and not before. Test notifications use a nil trigger so they are delivered immediately without becoming pending requests, hence they never count toward the cap.
- **Test button:** a shared `TestButton` used in the form (uses unsaved draft values, disabled when the title is invalid) and on each row. It calls `presentNow` and requests permission if undetermined. It works during a running session.
- **Foreground presentation:** a `UNUserNotificationCenterDelegate` returns banner/list presentation so deliveries show while Chelbo is active.
- **UI:** one window. Top: session section (attached notifications, Start/Stop, permission-denied banner, cap info block when applicable). Below: list of all notifications (title, "Every N min", Test button, attach toggle) with toolbar "+" and ⌘N. Create/edit share one sheet (title, message, interval `TextField` + `Stepper`, inline validation, Test). Double-click or an Edit menu item edits; context menu, toolbar, and Delete key delete.
- **Validation:** pure `NotificationDraft` value type validating title (trimmed non-empty) and interval (1...10080), shared by create and edit and unit tested.
- **Permission timing:** request on first Start or Test so the prompt has context.

## Risks / Trade-offs

- [System caps pending local notifications at 64] → Attach limit plus the info block above 60.
- [Repeating trigger cannot align to wall-clock times; first fire is one interval after Start] → Documented in spec.
- [Force-quit or crash cannot run the quit handler, so notifications could keep firing until next launch] → Cancel-all at launch; accepted limitation.
- [Denied permission silently drops deliveries] → Persistent banner and Settings shortcut.
- [Existing `Item` store on dev machines] → Placeholder never shipped; no migration needed.
