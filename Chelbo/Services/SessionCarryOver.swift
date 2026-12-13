import Foundation
import SwiftData

/// Moves the attachments of the former single session into a named session.
/// Clearing `isAttached` makes this run once.
enum SessionCarryOver {
    static let sessionName = "Session"

    static func run(in context: ModelContext) throws {
        let attached = try context.fetch(
            FetchDescriptor<IntervalNotification>(predicate: #Predicate { $0.isAttached })
        )
        guard !attached.isEmpty else { return }
        if try context.fetchCount(FetchDescriptor<NotificationSession>()) == 0 {
            let session = NotificationSession(name: sessionName)
            context.insert(session)
            session.notifications = attached
        }
        for notification in attached {
            notification.isAttached = false
        }
        try context.save()
    }
}
