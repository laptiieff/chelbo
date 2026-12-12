import Foundation
import Observation
import SwiftData

/// Owns the session lifecycle and enforces its rules: nothing is scheduled
/// until `start`, attached notifications are locked while running, and the
/// macOS cap on scheduled notifications is respected.
@Observable
final class SessionController {
    /// macOS allows at most 64 pending local notifications per app.
    static let systemLimit = 64
    /// The cap info block appears only once more than this many are attached.
    static let warningThreshold = 60

    struct CapInfo: Equatable {
        let attachedCount: Int
        var remaining: Int { max(0, SessionController.systemLimit - attachedCount) }
        var isAtLimit: Bool { attachedCount >= SessionController.systemLimit }
    }

    private(set) var isRunning = false
    private(set) var authorization: NotificationAuthorization = .notDetermined
    private(set) var errorMessage: String?

    @ObservationIgnored private let scheduler: any NotificationScheduling
    @ObservationIgnored private var isStarting = false

    init(scheduler: any NotificationScheduling) {
        self.scheduler = scheduler
    }

    // MARK: Rules

    /// Attached notifications are locked (no edit, delete, or detach) while the session runs.
    func canModify(_ notification: IntervalNotification) -> Bool {
        !(isRunning && notification.isAttached)
    }

    func capInfo(attachedCount: Int) -> CapInfo? {
        attachedCount > Self.warningThreshold ? CapInfo(attachedCount: attachedCount) : nil
    }

    // MARK: Attach / detach / edit / delete

    @discardableResult
    func attach(_ notification: IntervalNotification, attachedCount: Int) -> Bool {
        guard !isRunning, !notification.isAttached, attachedCount < Self.systemLimit else { return false }
        notification.isAttached = true
        return true
    }

    @discardableResult
    func detach(_ notification: IntervalNotification) -> Bool {
        guard canModify(notification) else { return false }
        notification.isAttached = false
        return true
    }

    @discardableResult
    func update(_ notification: IntervalNotification, with draft: NotificationDraft) -> Bool {
        guard canModify(notification), draft.isValid else { return false }
        notification.apply(draft)
        return true
    }

    @discardableResult
    func delete(_ notification: IntervalNotification, in context: ModelContext) -> Bool {
        guard canModify(notification) else { return false }
        context.delete(notification)
        return true
    }

    // MARK: Session

    func refreshAuthorization() async {
        authorization = await scheduler.authorizationStatus()
    }

    @discardableResult
    func start(attached: [IntervalNotification]) async -> Bool {
        guard !isRunning, !isStarting, !attached.isEmpty, attached.count <= Self.systemLimit else { return false }
        isStarting = true
        defer { isStarting = false }
        errorMessage = nil
        await ensureAuthorization()
        do {
            for notification in attached {
                try await scheduler.schedule(
                    ScheduledNotification(
                        id: notification.id,
                        title: notification.title,
                        message: notification.message,
                        intervalMinutes: notification.intervalMinutes
                    )
                )
            }
            isRunning = true
            return true
        } catch {
            scheduler.cancelAll()
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Ends the session and cancels every scheduled notification.
    func stop() {
        scheduler.cancelAll()
        isRunning = false
    }

    // MARK: Test

    /// Shows a notification right now. Independent of the session and the cap.
    func test(title: String, message: String) async {
        errorMessage = nil
        await ensureAuthorization()
        do {
            try await scheduler.presentNow(title: title, message: message)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func ensureAuthorization() async {
        var status = await scheduler.authorizationStatus()
        if status == .notDetermined {
            status = await scheduler.requestAuthorization()
        }
        authorization = status
    }
}
