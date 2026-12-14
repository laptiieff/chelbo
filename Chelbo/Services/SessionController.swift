import Foundation
import Observation
import SwiftData

/// Owns the session lifecycle and enforces its rules: nothing is scheduled
/// until `start`, at most one session runs, what is running is locked, and the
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

    /// The running session. Never persisted.
    private(set) var runningSessionID: UUID?
    /// Set while `start` is in flight, which can wait on the permission prompt.
    private(set) var startingSessionID: UUID?
    /// When the running session was started. Nil while nothing runs.
    private(set) var startedAt: Date?
    private(set) var authorization: NotificationAuthorization = .notDetermined
    private(set) var errorMessage: String?

    var isRunning: Bool { runningSessionID != nil }

    @ObservationIgnored private let scheduler: any NotificationScheduling
    @ObservationIgnored private let now: () -> Date
    /// Intervals of the notifications being scheduled, keyed by id.
    private var sessionIntervals: [UUID: Int] = [:]
    @ObservationIgnored private var cleanupTask: Task<Void, Never>?
    @ObservationIgnored private var activity: (any NSObjectProtocol)?

    init(scheduler: any NotificationScheduling, now: @escaping () -> Date = { .now }) {
        self.scheduler = scheduler
        self.now = now
    }

    // MARK: Rules

    /// A running (or starting) session can't have its notifications changed, or be deleted.
    func isLocked(_ session: NotificationSession) -> Bool {
        session.id == runningSessionID || session.id == startingSessionID
    }

    /// Notifications of the running session can't be edited or deleted from anywhere.
    func canModify(_ notification: IntervalNotification) -> Bool {
        sessionIntervals[notification.id] == nil
    }

    /// Whether one more notification can be attached to the session.
    func canAdd(to session: NotificationSession) -> Bool {
        !isLocked(session) && session.entries.count < Self.systemLimit
    }

    func capInfo(attachedCount: Int) -> CapInfo? {
        attachedCount > Self.warningThreshold ? CapInfo(attachedCount: attachedCount) : nil
    }

    // MARK: Notifications

    /// Saves a new notification and attaches it to `session`, repeating every
    /// `intervalMinutes`. A session that can't take it leaves the notification
    /// saved but unattached. An unusable interval for one that can saves nothing.
    @discardableResult
    func create(
        _ draft: NotificationDraft,
        for session: NotificationSession? = nil,
        every intervalMinutes: Int = IntervalRule.defaultMinutes,
        in context: ModelContext
    ) -> IntervalNotification? {
        let target = session.flatMap { canAdd(to: $0) ? $0 : nil }
        guard draft.isValid, target == nil || IntervalRule.isValid(intervalMinutes) else { return nil }
        let notification = IntervalNotification(draft: draft)
        context.insert(notification)
        if let target {
            attach(notification, to: target, every: intervalMinutes)
        }
        return notification
    }

    /// Copies a notification, attaching the copy to `session` if given, at the
    /// original's interval there. Does nothing if that session can't take it.
    @discardableResult
    func duplicate(
        _ notification: IntervalNotification,
        into session: NotificationSession? = nil,
        in context: ModelContext
    ) -> IntervalNotification? {
        if let session, !canAdd(to: session) { return nil }
        var draft = notification.draft
        draft.title = String(localized: "\(notification.title) copy")
        let interval = session?.entry(for: notification)?.intervalMinutes
        return create(draft, for: session, every: interval ?? IntervalRule.defaultMinutes, in: context)
    }

    @discardableResult
    func attach(
        _ notification: IntervalNotification,
        to session: NotificationSession,
        every intervalMinutes: Int
    ) -> Bool {
        guard canAdd(to: session), !session.contains(notification),
              IntervalRule.isValid(intervalMinutes), let context = session.modelContext
        else { return false }
        let entry = SessionEntry(intervalMinutes: intervalMinutes)
        context.insert(entry)
        entry.session = session
        entry.notification = notification
        return true
    }

    @discardableResult
    func changeInterval(
        of notification: IntervalNotification,
        in session: NotificationSession,
        to intervalMinutes: Int
    ) -> Bool {
        guard !isLocked(session), IntervalRule.isValid(intervalMinutes),
              let entry = session.entry(for: notification)
        else { return false }
        entry.intervalMinutes = intervalMinutes
        return true
    }

    @discardableResult
    func detach(_ notification: IntervalNotification, from session: NotificationSession) -> Bool {
        guard !isLocked(session) else { return false }
        if let entry = session.entry(for: notification) {
            remove(entry)
        }
        return true
    }

    /// Takes the entry out of both owners first, so views update without waiting for a save.
    private func remove(_ entry: SessionEntry) {
        let context = entry.modelContext
        entry.session?.entries.removeAll { $0.id == entry.id }
        entry.notification?.entries.removeAll { $0.id == entry.id }
        context?.delete(entry)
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
        for entry in notification.entries {
            remove(entry)
        }
        context.delete(notification)
        return true
    }

    // MARK: Sessions

    /// A draft for `name` that knows which names are taken. Pass the session being renamed.
    func nameDraft(
        _ name: String,
        renaming session: NotificationSession? = nil,
        in context: ModelContext
    ) -> SessionNameDraft {
        let others = (try? context.fetch(FetchDescriptor<NotificationSession>())) ?? []
        return SessionNameDraft(name: name, otherNames: others.filter { $0.id != session?.id }.map(\.name))
    }

    /// Returns the new session, or nil if the name is not acceptable.
    @discardableResult
    func createSession(named name: String, in context: ModelContext) -> NotificationSession? {
        let draft = nameDraft(name, in: context)
        guard draft.isValid else { return nil }
        let session = NotificationSession(name: draft.trimmedName)
        context.insert(session)
        return session
    }

    @discardableResult
    func rename(_ session: NotificationSession, to name: String, in context: ModelContext) -> Bool {
        let draft = nameDraft(name, renaming: session, in: context)
        guard draft.isValid else { return false }
        session.name = draft.trimmedName
        return true
    }

    /// Deletes the session but none of its notifications.
    @discardableResult
    func delete(_ session: NotificationSession, in context: ModelContext) -> Bool {
        guard !isLocked(session) else { return false }
        for entry in session.entries {
            remove(entry)
        }
        context.delete(session)
        return true
    }

    // MARK: Running

    func refreshAuthorization() async {
        authorization = await scheduler.authorizationStatus()
    }

    @discardableResult
    func start(_ session: NotificationSession) async -> Bool {
        // Taken now, so a change during the permission prompt can't slip in.
        let notifications = session.entries.compactMap { entry in
            entry.notification.map {
                ScheduledNotification(
                    id: $0.id,
                    title: $0.title,
                    message: $0.message,
                    intervalMinutes: entry.intervalMinutes
                )
            }
        }
        guard !isRunning, startingSessionID == nil,
              !notifications.isEmpty, notifications.count <= Self.systemLimit
        else { return false }
        startingSessionID = session.id
        defer { startingSessionID = nil }
        // Locks these notifications before the first suspension point.
        sessionIntervals = Dictionary(
            notifications.map { ($0.id, $0.intervalMinutes) },
            uniquingKeysWith: { first, _ in first }
        )
        errorMessage = nil
        await ensureAuthorization()
        // A leftover from an earlier session would silence the first delivery.
        scheduler.removeDelivered(ids: notifications.map(\.id))
        // Countdowns are measured from here, not from before the permission prompt.
        let start = now()
        do {
            for notification in notifications {
                try await scheduler.schedule(notification)
            }
            startedAt = start
            runningSessionID = session.id
            beginCleanup()
            return true
        } catch {
            scheduler.cancelAll()
            sessionIntervals = [:]
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Ends the running session and cancels every scheduled notification.
    func stop() {
        endCleanup()
        scheduler.cancelAll()
        runningSessionID = nil
        startedAt = nil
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
