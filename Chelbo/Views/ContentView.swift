import SwiftUI
import SwiftData

enum NotificationFormMode: Identifiable {
    case new
    case edit(IntervalNotification)

    var id: String {
        switch self {
        case .new: "new"
        case .edit(let notification): notification.id.uuidString
        }
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(SessionController.self) private var session
    @Query(sort: \IntervalNotification.createdAt, order: .reverse) private var notifications: [IntervalNotification]
    @Query private var allSessions: [NotificationSession]
    @AppStorage("selectedSessionID") private var selectedSessionID = ""

    @State private var selection: Set<UUID> = []
    @State private var form: NotificationFormMode?
    @State private var sessionForm: SessionFormMode?

    private var sessions: [NotificationSession] {
        allSessions.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// The stored selection, or the first session by name if it no longer exists.
    private var selectedSession: NotificationSession? {
        sessions.first { $0.id.uuidString == selectedSessionID } ?? sessions.first
    }

    private var selectedNotifications: [IntervalNotification] {
        notifications.filter { selection.contains($0.id) }
    }

    var body: some View {
        VStack(spacing: 0) {
            SessionSection(
                sessions: sessions,
                selected: selectedSession,
                notifications: notifications,
                select: { selectedSessionID = $0.id.uuidString },
                showForm: { sessionForm = $0 }
            )
            .sheet(item: $sessionForm) { mode in
                SessionNameView(mode: mode) { selectedSessionID = $0.id.uuidString }
            }
            Divider()
            notificationList
        }
        .frame(minWidth: 580, minHeight: 480)
        .sheet(item: $form) { mode in
            NotificationFormView(mode: mode)
        }
        .focusedSceneValue(\.newNotificationAction, NewNotificationAction { form = .new })
        .focusedSceneValue(\.newSessionAction, NewSessionAction { sessionForm = .new })
        .onChange(of: selectedSession?.id, initial: true) { _, id in
            // Persist a fallback so a later rename can't move the selection.
            if let id { selectedSessionID = id.uuidString }
        }
        .task { await session.refreshAuthorization() }
        .toolbar {
            ToolbarItemGroup {
                Button("New Notification", systemImage: "plus") { form = .new }
                    .help("Create a notification")
                Button("Edit", systemImage: "pencil") { edit(selectedNotifications) }
                    .help("Edit the selected notification")
                    .disabled(!canModifySelection || selectedNotifications.count != 1)
                Button("Delete", systemImage: "trash") { delete(selectedNotifications) }
                    .help("Delete the selected notifications")
                    .disabled(!canModifySelection || selectedNotifications.isEmpty)
            }
        }
    }

    private var canModifySelection: Bool {
        selectedNotifications.allSatisfy { session.canModify($0) }
    }

    private var notificationList: some View {
        List(selection: $selection) {
            Section("Notifications") {
                ForEach(notifications) { notification in
                    NotificationRow(notification: notification, selectedSession: selectedSession)
                }
            }
        }
        .overlay {
            if notifications.isEmpty {
                ContentUnavailableView(
                    "No Notifications",
                    systemImage: "bell",
                    description: Text("Create a notification with the + button or ⌘N.")
                )
            }
        }
        .contextMenu(forSelectionType: UUID.self) { ids in
            let items = notifications.filter { ids.contains($0.id) }
            let editable = !items.isEmpty && items.allSatisfy { session.canModify($0) }
            Button("Edit", systemImage: "pencil") { edit(items) }
                .disabled(!editable || items.count != 1)
            Button("Delete", systemImage: "trash", role: .destructive) { delete(items) }
                .disabled(!editable)
        } primaryAction: { ids in
            edit(notifications.filter { ids.contains($0.id) })
        }
        .onDeleteCommand { delete(selectedNotifications) }
    }

    private func edit(_ items: [IntervalNotification]) {
        guard items.count == 1, let item = items.first, session.canModify(item) else { return }
        form = .edit(item)
    }

    private func delete(_ items: [IntervalNotification]) {
        for item in items {
            session.delete(item, in: modelContext)
        }
        selection.subtract(items.map(\.id))
    }
}

#Preview {
    ContentView()
        .environment(SessionController(scheduler: UserNotificationScheduler()))
        .modelContainer(for: [IntervalNotification.self, NotificationSession.self], inMemory: true)
}
