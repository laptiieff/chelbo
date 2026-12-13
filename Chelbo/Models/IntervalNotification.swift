import Foundation
import SwiftData

/// A user-defined notification that repeats every `intervalMinutes`
/// while a session containing it is running.
@Model
final class IntervalNotification {
    @Attribute(.unique) var id: UUID
    var title: String
    var message: String
    var intervalMinutes: Int
    var createdAt: Date
    /// Migration only: marked attachment to the former single session.
    /// Read once by `SessionCarryOver`; use `sessions` instead.
    var isAttached: Bool
    /// Sessions this notification is attached to.
    var sessions: [NotificationSession] = []

    init(
        id: UUID = UUID(),
        title: String,
        message: String = "",
        intervalMinutes: Int = 15,
        createdAt: Date = .now,
        isAttached: Bool = false
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.intervalMinutes = intervalMinutes
        self.createdAt = createdAt
        self.isAttached = isAttached
    }

    convenience init(draft: NotificationDraft) {
        self.init(title: draft.trimmedTitle, message: draft.message, intervalMinutes: draft.intervalMinutes)
    }

    var draft: NotificationDraft {
        NotificationDraft(title: title, message: message, intervalMinutes: intervalMinutes)
    }

    func apply(_ draft: NotificationDraft) {
        title = draft.trimmedTitle
        message = draft.message
        intervalMinutes = draft.intervalMinutes
    }
}
