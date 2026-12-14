import Foundation
import SwiftData

/// One notification attached to one session, repeating at that session's own pace.
@Model
final class SessionEntry {
    @Attribute(.unique) var id: UUID
    var intervalMinutes: Int
    /// Both are set for as long as the entry exists.
    var session: NotificationSession?
    var notification: IntervalNotification?

    init(id: UUID = UUID(), intervalMinutes: Int) {
        self.id = id
        self.intervalMinutes = intervalMinutes
    }
}
