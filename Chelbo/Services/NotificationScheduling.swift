import Foundation
import UserNotifications

enum NotificationAuthorization: Equatable, Sendable {
    case notDetermined
    case denied
    case authorized
}

struct ScheduledNotification: Equatable, Sendable {
    let id: UUID
    let title: String
    let message: String
    let intervalMinutes: Int
}

struct DeliveredNotification: Equatable, Sendable {
    let id: UUID
    let date: Date
}

/// Abstraction over the system notification center so session logic can be
/// tested without delivering real notifications.
protocol NotificationScheduling: AnyObject {
    func authorizationStatus() async -> NotificationAuthorization
    func requestAuthorization() async -> NotificationAuthorization
    /// Schedules a repeating notification, replacing any with the same id.
    func schedule(_ notification: ScheduledNotification) async throws
    /// Cancels every pending scheduled notification. Synchronous so it can run during app termination.
    func cancelAll()
    /// Shows a notification immediately without scheduling anything.
    func presentNow(title: String, message: String) async throws
    /// Scheduled notifications currently sitting in Notification Center.
    func delivered() async -> [DeliveredNotification]
    func removeDelivered(ids: [UUID])
}

final class UserNotificationScheduler: NSObject, NotificationScheduling, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    func authorizationStatus() async -> NotificationAuthorization {
        Self.map(await center.notificationSettings().authorizationStatus)
    }

    func requestAuthorization() async -> NotificationAuthorization {
        _ = try? await center.requestAuthorization(options: [.alert, .sound])
        return await authorizationStatus()
    }

    func schedule(_ notification: ScheduledNotification) async throws {
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(notification.intervalMinutes * 60),
            repeats: true
        )
        let request = UNNotificationRequest(
            identifier: notification.id.uuidString,
            content: Self.content(title: notification.title, message: notification.message),
            trigger: trigger
        )
        try await center.add(request)
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    func presentNow(title: String, message: String) async throws {
        // A nil trigger delivers immediately and never becomes a pending request.
        let request = UNNotificationRequest(
            identifier: "test-\(UUID().uuidString)",
            content: Self.content(title: title, message: message),
            trigger: nil
        )
        try await center.add(request)
    }

    func delivered() async -> [DeliveredNotification] {
        // Test notifications have non-UUID identifiers and are skipped.
        await center.deliveredNotifications().compactMap { notification in
            UUID(uuidString: notification.request.identifier).map {
                DeliveredNotification(id: $0, date: notification.date)
            }
        }
    }

    func removeDelivered(ids: [UUID]) {
        center.removeDeliveredNotifications(withIdentifiers: ids.map(\.uuidString))
    }

    // Show banners even while Chelbo is the active app.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    private static func content(title: String, message: String) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = .default
        return content
    }

    private static func map(_ status: UNAuthorizationStatus) -> NotificationAuthorization {
        switch status {
        case .notDetermined: .notDetermined
        case .denied: .denied
        default: .authorized
        }
    }
}
