import SwiftUI
import SwiftData

/// The library of every notification.
struct AllNotificationsView: View {
    /// Newest first.
    let notifications: [IntervalNotification]
    /// Sorted by name.
    let sessions: [NotificationSession]
    @Binding var selection: Set<UUID>
    let showForm: (NotificationFormMode) -> Void
    let askInterval: (IntervalRequest) -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(SessionController.self) private var session

    var body: some View {
        VStack(spacing: 0) {
            NoticesView(cap: nil)
            table
        }
        .navigationTitle("Notifications")
        .navigationSubtitle(countText)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New Notification", systemImage: "plus") { showForm(.new(nil)) }
                    .help("Create a notification")
            }
            if let running = sessions.first(where: { $0.id == session.runningSessionID }) {
                ToolbarSpacer(.fixed, placement: .primaryAction)
                ToolbarItem(placement: .primaryAction) {
                    Button("Stop “\(running.name)”", systemImage: "stop.fill") { session.stop() }
                        .labelStyle(.titleAndIcon)
                        .buttonStyle(.borderedProminent)
                }
            }
        }
    }

    private var countText: String {
        if notifications.isEmpty {
            String(localized: "No notifications")
        } else {
            String(AttributedString(localized: "^[\(notifications.count) notification](inflect: true)").characters)
        }
    }

    private var table: some View {
        Table(notifications, selection: $selection) {
            TableColumn("Name") { notification in
                NotificationSummary(notification: notification)
            }
            TableColumn("Sessions") { notification in
                Text(sessionNames(of: notification))
            }
        }
        .alternatingRowBackgrounds(.disabled)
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
            let items = selected(ids)
            if !items.isEmpty {
                NotificationMenu(
                    items: items,
                    viewed: nil,
                    sessions: sessions,
                    controller: session,
                    context: modelContext,
                    edit: { edit(items) },
                    askInterval: askInterval
                )
            }
        } primaryAction: { ids in
            edit(selected(ids))
        }
        .onDeleteCommand {
            for item in selected(selection) {
                session.delete(item, in: modelContext)
            }
        }
    }

    private func selected(_ ids: Set<UUID>) -> [IntervalNotification] {
        notifications.filter { ids.contains($0.id) }
    }

    private func sessionNames(of notification: IntervalNotification) -> String {
        sessions.compactMap { item in
            item.entry(for: notification).map {
                String(localized: "\(item.name) (\($0.intervalMinutes) min)")
            }
        }
        .joined(separator: ", ")
    }

    private func edit(_ items: [IntervalNotification]) {
        guard items.count == 1, let item = items.first, session.canModify(item) else { return }
        showForm(.edit(item))
    }
}
