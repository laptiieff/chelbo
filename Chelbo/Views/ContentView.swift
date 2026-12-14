import SwiftUI
import SwiftData

enum NotificationFormMode: Identifiable {
    /// A new notification, attached to the session if there is one.
    case new(NotificationSession?)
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
    /// A `SidebarItem`. The key predates the sidebar, so an earlier selection carries over.
    @AppStorage("selectedSessionID") private var storedSelection = ""

    @State private var tableSelection: Set<UUID> = []
    @State private var form: NotificationFormMode?
    @State private var sessionForm: SessionFormMode?
    @State private var intervalRequest: IntervalRequest?
    @State private var sessionToDelete: NotificationSession?

    private var sessions: [NotificationSession] {
        allSessions.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private var selection: SidebarItem {
        SidebarItem.resolve(storedSelection, sessionIDs: sessions.map(\.id))
    }

    private var selectedSession: NotificationSession? {
        guard case .session(let id) = selection else { return nil }
        return sessions.first { $0.id == id }
    }

    var body: some View {
        NavigationSplitView {
            SidebarView(
                sessions: sessions,
                notificationCount: notifications.count,
                selection: Binding(get: { selection }, set: { storedSelection = $0.storedValue }),
                showForm: { sessionForm = $0 },
                confirmDelete: { sessionToDelete = $0 }
            )
            .navigationSplitViewColumnWidth(min: 180, ideal: 208, max: 320)
        } detail: {
            detail
        }
        .frame(minWidth: 720, minHeight: 420)
        .sheet(item: $form) { mode in
            NotificationFormView(mode: mode)
        }
        .sheet(item: $intervalRequest) { request in
            IntervalView(request: request)
        }
        .sheet(item: $sessionForm) { mode in
            SessionNameView(mode: mode) { storedSelection = SidebarItem.session($0.id).storedValue }
        }
        .confirmationDialog(
            "Delete the session “\(sessionToDelete?.name ?? "")”?",
            isPresented: Binding(get: { sessionToDelete != nil }, set: { if !$0 { sessionToDelete = nil } }),
            presenting: sessionToDelete
        ) { doomed in
            Button("Delete", role: .destructive) { session.delete(doomed, in: modelContext) }
        } message: { _ in
            Text("Its notifications stay in All Notifications.")
        }
        .focusedSceneValue(\.newNotificationAction, newNotificationAction)
        .focusedSceneValue(\.newSessionAction, NewSessionAction { sessionForm = .new })
        .focusedSceneValue(\.duplicateAction, duplicateAction)
        .onChange(of: sessions.map(\.id), initial: true) {
            // Persist a session fallback so a later rename can't move the selection.
            // Only when the list changes: a just created session is selected before
            // the query returns it, and must not be overwritten meanwhile.
            if case .session = selection { storedSelection = selection.storedValue }
        }
        .task { await session.refreshAuthorization() }
    }

    @ViewBuilder
    private var detail: some View {
        if let selectedSession {
            SessionDetailView(
                selected: selectedSession,
                sessions: sessions,
                notifications: notifications.filter { selectedSession.contains($0) },
                showForm: { form = $0 },
                askInterval: { intervalRequest = $0 },
                showSessionForm: { sessionForm = $0 },
                confirmDelete: { sessionToDelete = $0 }
            )
        } else {
            AllNotificationsView(
                notifications: notifications,
                sessions: sessions,
                selection: $tableSelection,
                showForm: { form = $0 },
                askInterval: { intervalRequest = $0 }
            )
        }
    }

    private var newNotificationAction: NewNotificationAction {
        let target = selectedSession
        return NewNotificationAction(sessionID: target?.id) { form = .new(target) }
    }

    /// Duplicates the rows selected in the table.
    private var duplicateAction: DuplicateAction? {
        guard selection == .allNotifications else { return nil }
        let items = notifications.filter { tableSelection.contains($0.id) }
        guard !items.isEmpty else { return nil }
        return DuplicateAction(ids: items.map(\.id)) {
            for item in items {
                session.duplicate(item, in: modelContext)
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(SessionController(scheduler: UserNotificationScheduler()))
        .modelContainer(for: [IntervalNotification.self, NotificationSession.self, SessionEntry.self], inMemory: true)
}
