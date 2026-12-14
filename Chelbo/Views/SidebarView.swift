import SwiftUI

struct SidebarView: View {
    /// Sorted by name.
    let sessions: [NotificationSession]
    let notificationCount: Int
    @Binding var selection: SidebarItem
    let showForm: (SessionFormMode) -> Void
    let confirmDelete: (NotificationSession) -> Void

    @Environment(SessionController.self) private var session

    var body: some View {
        List(selection: Binding<SidebarItem?>(
            get: { selection },
            set: { if let item = $0 { selection = item } }
        )) {
            row("All Notifications", systemImage: "bell") {
                count(notificationCount)
            }
            .tag(SidebarItem.allNotifications)

            Section {
                ForEach(sessions) { item in
                    row(item.name, systemImage: "rectangle.stack") {
                        if item.id == session.runningSessionID {
                            Image(systemName: "play.fill")
                                .imageScale(.small)
                                // The accent would vanish into the selection highlight.
                                .foregroundStyle(selection == .session(item.id)
                                    ? AnyShapeStyle(.primary) : AnyShapeStyle(.tint))
                                .accessibilityLabel("Running")
                        } else {
                            count(item.notifications.count)
                        }
                    }
                    .tag(SidebarItem.session(item.id))
                    .contextMenu {
                        Button("Rename…", systemImage: "pencil") { showForm(.rename(item)) }
                        Button("Delete…", systemImage: "trash", role: .destructive) { confirmDelete(item) }
                            .disabled(session.isLocked(item))
                    }
                }
            } header: {
                HStack {
                    Text("Sessions")
                    Spacer()
                    Button("New Session", systemImage: "plus") { showForm(.new) }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.borderless)
                        .help("New session")
                }
                // Headers sit closer to the sidebar's edge than rows do;
                // this lines the button up with the rows' counts.
                .padding(.trailing, 12)
            }
        }
    }

    private func row(
        _ title: String,
        systemImage: String,
        @ViewBuilder trailing: () -> some View
    ) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
                .lineLimit(1)
            Spacer()
            trailing()
        }
    }

    private func count(_ value: Int) -> some View {
        Text(value, format: .number)
            .foregroundStyle(.secondary)
            .monospacedDigit()
    }
}
