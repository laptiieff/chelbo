import SwiftUI
import SwiftData

/// One session: its notifications and the controls to run it.
struct SessionDetailView: View {
    let selected: NotificationSession
    /// Sorted by name.
    let sessions: [NotificationSession]
    /// The session's notifications, newest first.
    let notifications: [IntervalNotification]
    let showForm: (NotificationFormMode) -> Void
    let askInterval: (IntervalRequest) -> Void
    let showSessionForm: (SessionFormMode) -> Void
    let confirmDelete: (NotificationSession) -> Void

    @Environment(SessionController.self) private var session

    private var isRunning: Bool { selected.id == session.runningSessionID }

    private var runningName: String? {
        sessions.first { $0.id == session.runningSessionID }?.name
    }

    var body: some View {
        VStack(spacing: 0) {
            NoticesView(cap: session.capInfo(attachedCount: notifications.count))
            if notifications.isEmpty {
                emptyState
                    .frame(maxHeight: .infinity)
            } else {
                list
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        // The window keeps the name; the header below replaces the drawn title,
        // which on macOS has no title menu.
        .navigationTitle(selected.name)
        .toolbar(removing: .title)
        .toolbar {
            ToolbarItem(placement: .navigation) {
                header
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarSpacer(.flexible)
            ToolbarItem(placement: .primaryAction) {
                Button("New Notification", systemImage: "plus") { showForm(.new(selected)) }
                    .help("Add a notification to this session")
                    .disabled(!session.canAdd(to: selected))
            }
            ToolbarSpacer(.fixed, placement: .primaryAction)
            ToolbarItem(placement: .primaryAction) {
                runButton
            }
        }
    }

    /// The session name with its menu, above the status line.
    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Menu {
                Button("Rename…", systemImage: "pencil") { showSessionForm(.rename(selected)) }
                Button("Delete…", systemImage: "trash", role: .destructive) { confirmDelete(selected) }
                    .disabled(session.isLocked(selected))
            } label: {
                HStack(spacing: 6) {
                    Text(selected.name)
                        .font(.title3.bold())
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                .contentShape(.rect)
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .fixedSize()
            status
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 8)
    }

    /// Ticks while this session runs.
    @ViewBuilder
    private var status: some View {
        if isRunning, let startedAt = session.startedAt {
            TimelineView(.periodic(from: startedAt, by: 1)) { context in
                let elapsed = SessionProgress(startedAt: startedAt, now: context.date).elapsed
                Text("Running for \(SessionProgress.format(elapsed))")
                    .monospacedDigit()
            }
        } else {
            Text(countText)
        }
    }

    private var countText: String {
        if notifications.isEmpty {
            String(localized: "No notifications")
        } else {
            String(AttributedString(localized: "^[\(notifications.count) notification](inflect: true)").characters)
        }
    }

    @ViewBuilder
    private var runButton: some View {
        if let runningName {
            Button {
                session.stop()
            } label: {
                if isRunning {
                    Label("Stop", systemImage: "stop.fill")
                } else {
                    Label("Stop “\(runningName)”", systemImage: "stop.fill")
                }
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(.borderedProminent)
        } else {
            Button("Start", systemImage: "play.fill") {
                Task { await session.start(selected) }
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(.borderedProminent)
            .disabled(notifications.isEmpty || session.startingSessionID != nil)
        }
    }

    private var list: some View {
        Form {
            Section {
                ForEach(notifications) { notification in
                    NotificationRow(
                        notification: notification,
                        viewed: selected,
                        sessions: sessions,
                        startedAt: isRunning ? session.startedAt : nil,
                        edit: { showForm(.edit(notification)) },
                        askInterval: askInterval
                    )
                }
            } footer: {
                if !isRunning {
                    Text("Each notification repeats until you stop the session or quit Chelbo.")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .formStyle(.grouped)
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Notifications", systemImage: "bell")
        } description: {
            Text("Add a notification to this session before you start it.")
        } actions: {
            Button("Add Notification…") { showForm(.new(selected)) }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .disabled(!session.canAdd(to: selected))
        }
    }
}
