import SwiftUI

struct NotificationRow: View {
    let notification: IntervalNotification
    let selectedSession: NotificationSession?
    @Environment(SessionController.self) private var session

    private var isAttached: Bool { selectedSession?.contains(notification) ?? false }

    private var canChangeAttachment: Bool {
        selectedSession.map { !session.isLocked($0) } ?? false
    }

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
            if !session.canModify(notification) {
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
                isAttached ? "Remove" : "Add to Session",
                systemImage: isAttached ? "minus.circle" : "plus.circle"
            ) {
                guard let selectedSession else { return }
                if isAttached {
                    session.detach(notification, from: selectedSession)
                } else {
                    session.attach(notification, to: selectedSession)
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(!canChangeAttachment)
            .help(isAttached ? "Remove from the selected session" : "Add to the selected session")
        }
        .padding(.vertical, 2)
    }
}
