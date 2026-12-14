import SwiftUI
import SwiftData

/// A notification in the session view.
struct NotificationRow: View {
    let notification: IntervalNotification
    let viewed: NotificationSession
    let sessions: [NotificationSession]
    /// Set while the viewed session runs, which shows the countdown.
    let startedAt: Date?
    let edit: () -> Void
    let askInterval: (IntervalRequest) -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(SessionController.self) private var session

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "stopwatch")
                .font(.title2)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                NotificationSummary(notification: notification, titleWeight: .semibold)
                Text("Every ^[\(intervalMinutes) minute](inflect: true)")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let startedAt {
                countdown(startedAt: startedAt)
            }
            Menu("Actions", systemImage: "ellipsis") { menu }
                .labelStyle(.iconOnly)
                .menuStyle(.button)
                .buttonStyle(.borderless)
                .menuIndicator(.hidden)
                .fixedSize()
                .help("Actions")
        }
        .padding(.vertical, 6)
        .contentShape(.rect)
        .contextMenu { menu }
    }

    /// The interval in the viewed session.
    private var intervalMinutes: Int {
        viewed.entry(for: notification)?.intervalMinutes ?? IntervalRule.defaultMinutes
    }

    private var menu: NotificationMenu {
        NotificationMenu(
            items: [notification],
            viewed: viewed,
            sessions: sessions,
            controller: session,
            context: modelContext,
            edit: edit,
            askInterval: askInterval
        )
    }

    private func countdown(startedAt: Date) -> some View {
        TimelineView(.periodic(from: startedAt, by: 1)) { context in
            let progress = SessionProgress(startedAt: startedAt, now: context.date)
            let left = SessionProgress.format(progress.remaining(intervalMinutes: intervalMinutes))
            VStack(alignment: .trailing, spacing: 6) {
                Text("Next in \(Text(left).fontWeight(.semibold))")
                    .monospacedDigit()
                ProgressView(value: progress.fraction(intervalMinutes: intervalMinutes))
                    .progressViewStyle(.linear)
                    .labelsHidden()
            }
            .frame(width: 140)
        }
    }
}
