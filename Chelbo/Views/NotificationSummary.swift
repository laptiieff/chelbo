import SwiftUI

/// A notification's name with its message below, as shown in every list.
struct NotificationSummary: View {
    let notification: IntervalNotification
    var titleWeight: Font.Weight = .regular

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(notification.title)
                .fontWeight(titleWeight)
                .lineLimit(1)
            if !notification.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(notification.message)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .help(notification.message)
            }
        }
    }
}
