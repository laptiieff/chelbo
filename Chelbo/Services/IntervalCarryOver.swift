import Foundation
import SwiftData

/// Turns attachments from before intervals belonged to a session into entries,
/// each with the interval its notification had. Clearing the old link makes
/// this run once.
enum IntervalCarryOver {
    static func run(in context: ModelContext) throws {
        let sessions = try context.fetch(FetchDescriptor<NotificationSession>())
            .filter { !$0.notifications.isEmpty }
        guard !sessions.isEmpty else { return }
        for session in sessions {
            for notification in session.notifications where !session.contains(notification) {
                let entry = SessionEntry(intervalMinutes: notification.intervalMinutes)
                context.insert(entry)
                entry.session = session
                entry.notification = notification
            }
            session.notifications.removeAll()
        }
        try context.save()
    }
}
