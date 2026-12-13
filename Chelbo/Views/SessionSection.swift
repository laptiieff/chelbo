import SwiftUI
import SwiftData

struct SessionSection: View {
    /// Sorted by name.
    let sessions: [NotificationSession]
    let selected: NotificationSession?
    /// Every notification, newest first.
    let notifications: [IntervalNotification]
    let select: (NotificationSession) -> Void
    let showForm: (SessionFormMode) -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(SessionController.self) private var session
    @State private var isConfirmingDelete = false

    /// The selected session's notifications, in list order.
    private var attached: [IntervalNotification] {
        let ids = Set(selected?.notifications.map(\.id) ?? [])
        return notifications.filter { ids.contains($0.id) }
    }

    private var isSelectedRunning: Bool {
        selected != nil && selected?.id == session.runningSessionID
    }

    /// The running session when it isn't the selected one.
    private var runningElsewhere: NotificationSession? {
        guard !isSelectedRunning else { return nil }
        return sessions.first { $0.id == session.runningSessionID }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let selected {
                header(selected)
            }

            if session.authorization == .denied {
                InfoBlock(
                    systemImage: "bell.slash",
                    text: String(localized: "Notifications are turned off for Chelbo, so they won't be shown."),
                    tint: .orange
                ) {
                    Button("Open System Settings") { openNotificationSettings() }
                }
            }

            if let cap = session.capInfo(attachedCount: attached.count) {
                InfoBlock(systemImage: "info.circle", text: capText(cap), tint: .blue)
            }

            if let error = session.errorMessage {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.callout)
                    .foregroundStyle(.red)
            }

            if selected == nil {
                emptyState
            } else {
                attachedList
            }
        }
        .padding()
        .background(.background.secondary)
        .confirmationDialog(
            "Delete the session “\(selected?.name ?? "")”?",
            isPresented: $isConfirmingDelete
        ) {
            Button("Delete", role: .destructive) {
                if let selected {
                    session.delete(selected, in: modelContext)
                }
            }
        } message: {
            Text("Its notifications stay in the list.")
        }
    }

    private func header(_ selected: NotificationSession) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    sessionPicker(selected)
                    sessionMenu(selected)
                }
                Text(statusText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if session.isRunning {
                if let runningElsewhere {
                    Text("Running: \(runningElsewhere.name)")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Button("Stop", systemImage: "stop.fill") { session.stop() }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .controlSize(.large)
            } else {
                Button("Start", systemImage: "play.fill") {
                    Task { await session.start(selected) }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(attached.isEmpty || session.startingSessionID != nil)
            }
        }
    }

    private func sessionPicker(_ selected: NotificationSession) -> some View {
        Picker("Session", selection: Binding(
            get: { selected.id },
            set: { id in
                if let chosen = sessions.first(where: { $0.id == id }) {
                    select(chosen)
                }
            }
        )) {
            ForEach(sessions) { item in
                if item.id == session.runningSessionID {
                    Text("\(item.name) (running)").tag(item.id)
                } else {
                    Text(item.name).tag(item.id)
                }
            }
        }
        .labelsHidden()
        .fixedSize()
        .help("Choose a session")
    }

    private func sessionMenu(_ selected: NotificationSession) -> some View {
        Menu("Manage Sessions", systemImage: "ellipsis.circle") {
            Button("New Session…", systemImage: "plus") { showForm(.new) }
            Button("Rename…", systemImage: "pencil") { showForm(.rename(selected)) }
            Button("Delete…", systemImage: "trash", role: .destructive) { isConfirmingDelete = true }
                .disabled(session.isLocked(selected))
        }
        .labelStyle(.iconOnly)
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Create, rename, or delete sessions")
    }

    private var emptyState: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("No Sessions")
                    .font(.title2.bold())
                Text("Create a session, then add notifications to it.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("New Session", systemImage: "plus") { showForm(.new) }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
    }

    @ViewBuilder
    private var attachedList: some View {
        if attached.isEmpty {
            Text("Add notifications from the list below to include them in this session.")
                .font(.callout)
                .foregroundStyle(.secondary)
        } else {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(attached) { notification in
                        HStack {
                            Text(notification.title).lineLimit(1)
                            Text("· every \(notification.intervalMinutes) min")
                                .foregroundStyle(.secondary)
                            Spacer()
                            if let selected, session.isLocked(selected) {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(.secondary)
                                    .help("Locked while the session is running")
                            } else {
                                Button("Remove from session", systemImage: "xmark.circle.fill") {
                                    if let selected {
                                        session.detach(notification, from: selected)
                                    }
                                }
                                .labelStyle(.iconOnly)
                                .buttonStyle(.borderless)
                                .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .frame(maxHeight: 130)
        }
    }

    private var statusText: String {
        if isSelectedRunning {
            String(localized: "Running · \(attached.count) scheduled")
        } else if attached.isEmpty {
            String(localized: "Not running")
        } else {
            String(localized: "Not running · \(attached.count) attached")
        }
    }

    private func capText(_ cap: SessionController.CapInfo) -> String {
        if cap.isAtLimit {
            String(localized: "macOS allows at most \(SessionController.systemLimit) scheduled notifications. The session is full, so no more can be added.")
        } else {
            String(localized: "macOS allows at most \(SessionController.systemLimit) scheduled notifications. You can add \(cap.remaining) more.")
        }
    }

    private func openNotificationSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }
}

struct InfoBlock<Actions: View>: View {
    let systemImage: String
    let text: String
    let tint: Color
    @ViewBuilder var actions: Actions

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: systemImage).foregroundStyle(tint)
            Text(text)
            Spacer()
            actions
        }
        .font(.callout)
        .padding(10)
        .background(tint.opacity(0.12), in: .rect(cornerRadius: 8))
    }
}

extension InfoBlock where Actions == EmptyView {
    init(systemImage: String, text: String, tint: Color) {
        self.init(systemImage: systemImage, text: text, tint: tint) { EmptyView() }
    }
}
