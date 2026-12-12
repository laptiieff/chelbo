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
    /// Every repeat of a notification reuses its identifier, so macOS would replace
    /// an undismissed one without alerting. It is removed this long before the next repeat.
    static let removalLead: TimeInterval = 10
    private static let cleanupPeriod = Duration.seconds(5)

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
    @ObservationIgnored private var sessionIntervals: [UUID: Int] = [:]
    @ObservationIgnored private var cleanupTask: Task<Void, Never>?
    @ObservationIgnored private var activity: (any NSObjectProtocol)?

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
        // A leftover from an earlier session would silence the first delivery.
        scheduler.removeDelivered(ids: attached.map(\.id))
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
            sessionIntervals = Dictionary(
                attached.map { ($0.id, $0.intervalMinutes) },
                uniquingKeysWith: { first, _ in first }
            )
            isRunning = true
            beginCleanup()
            return true
        } catch {
            scheduler.cancelAll()
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Ends the session and cancels every scheduled notification.
    func stop() {
        endCleanup()
        scheduler.cancelAll()
        isRunning = false
    }

    // MARK: Delivered notifications

    /// Removes session notifications that are about to repeat, so the repeat alerts.
    func removeStaleDelivered(now: Date = .now) async {
        guard isRunning else { return }
        let delivered = await scheduler.delivered()
        guard isRunning else { return }
        let stale = delivered.filter { notification in
            guard let minutes = sessionIntervals[notification.id] else { return false }
            return now.timeIntervalSince(notification.date) >= TimeInterval(minutes * 60) - Self.removalLead
        }
        if !stale.isEmpty {
            scheduler.removeDelivered(ids: stale.map(\.id))
        }
    }

    private func beginCleanup() {
        // Keeps App Nap from throttling the loop; the Mac may still sleep.
        activity = ProcessInfo.processInfo.beginActivity(
            options: .userInitiatedAllowingIdleSystemSleep,
            reason: "A notification session is running"
        )
        cleanupTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.cleanupPeriod)
                guard !Task.isCancelled else { return }
                await self?.removeStaleDelivered()
            }
        }
    }

    private func endCleanup() {
        cleanupTask?.cancel()
        cleanupTask = nil
        sessionIntervals = [:]
        if let activity {
            ProcessInfo.processInfo.endActivity(activity)
        }
        activity = nil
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
