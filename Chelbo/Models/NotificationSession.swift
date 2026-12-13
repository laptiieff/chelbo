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
    /// Unordered. A notification can belong to any number of sessions.
    @Relationship(deleteRule: .nullify, inverse: \IntervalNotification.sessions)
    var notifications: [IntervalNotification] = []

    init(id: UUID = UUID(), name: String, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }

    func contains(_ notification: IntervalNotification) -> Bool {
        notifications.contains { $0.id == notification.id }
    }
}
