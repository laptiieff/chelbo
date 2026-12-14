import Foundation
import SwiftData

/// A named set of notifications that can be started together.
/// Which session is running is never persisted.
@Model
final class NotificationSession {
    @Attribute(.unique) var id: UUID
    /// Unique ignoring case. Enforced by `SessionNameDraft`, not by the store,
    /// which would silently merge sessions on a collision.
    var name: String
    var createdAt: Date
    /// Migration only: attachments from before `SessionEntry`; use `entries`.
    @Relationship(deleteRule: .nullify, inverse: \IntervalNotification.sessions)
    var notifications: [IntervalNotification] = []
    /// Unordered. At most one per notification.
    @Relationship(deleteRule: .cascade, inverse: \SessionEntry.session)
    var entries: [SessionEntry] = []

    init(id: UUID = UUID(), name: String, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }

    func entry(for notification: IntervalNotification) -> SessionEntry? {
        entries.first { $0.notification?.id == notification.id }
    }

    func contains(_ notification: IntervalNotification) -> Bool {
        entry(for: notification) != nil
    }
}
