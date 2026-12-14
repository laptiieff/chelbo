import Foundation
import SwiftData

/// A user-defined notification. How often it repeats is set by each session
/// it is attached to, see `SessionEntry`.
@Model
final class IntervalNotification {
    @Attribute(.unique) var id: UUID
    var title: String
    var message: String
    /// Migration only: the interval from before it moved to `SessionEntry`.
    /// Read once by `IntervalCarryOver`.
    var intervalMinutes: Int
    var createdAt: Date
    /// Migration only: marked attachment to the former single session.
    /// Read once by `SessionCarryOver`; use `sessions` instead.
    var isAttached: Bool
    /// Migration only: attachments from before `SessionEntry`; use `entries`.
    var sessions: [NotificationSession] = []
    /// One per session this notification is attached to.
    @Relationship(deleteRule: .cascade, inverse: \SessionEntry.notification)
    var entries: [SessionEntry] = []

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
        self.init(title: draft.trimmedTitle, message: draft.message)
    }

    var draft: NotificationDraft {
        NotificationDraft(title: title, message: message)
    }

    func apply(_ draft: NotificationDraft) {
        title = draft.trimmedTitle
        message = draft.message
    }
}
