import SwiftUI

struct NotificationRow: View {
    let notification: IntervalNotification
    let attachedCount: Int
    @Environment(SessionController.self) private var session

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(notification.title)
                    .lineLimit(1)
                Text("Every \(notification.intervalMinutes) min")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if notification.isAttached && session.isRunning {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.secondary)
                    .help("Locked while the session is running")
            }
            Button("Test", systemImage: "bell.badge") {
                Task { await session.test(title: notification.title, message: notification.message) }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .help("Show this notification now")

            Button(
                notification.isAttached ? "Remove" : "Add to Session",
                systemImage: notification.isAttached ? "minus.circle" : "plus.circle"
            ) {
                if notification.isAttached {
                    session.detach(notification)
                } else {
                    session.attach(notification, attachedCount: attachedCount)
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(session.isRunning)
            .help(notification.isAttached ? "Remove from the session" : "Add to the session")
        }
        .padding(.vertical, 2)
    }
}
