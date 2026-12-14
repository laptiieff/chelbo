import SwiftUI
import SwiftData

/// The actions on notifications, shared by the `…` button and the context menus.
struct NotificationMenu: View {
    let items: [IntervalNotification]
    /// The session being viewed, or nil in All Notifications.
    let viewed: NotificationSession?
    let sessions: [NotificationSession]
    let controller: SessionController
    let context: ModelContext
    let edit: () -> Void
    let askInterval: (IntervalRequest) -> Void

    private var canModify: Bool { items.allSatisfy { controller.canModify($0) } }

    var body: some View {
        if items.count == 1, let item = items.first {
            Button("Send Test Notification", systemImage: "bell.badge") {
                Task { await controller.test(title: item.title, message: item.message) }
            }
            Divider()
            Button("Edit…", systemImage: "pencil", action: edit)
                .disabled(!canModify)
            if let viewed {
                Button("Change Interval…", systemImage: "timer") { askInterval(.change(item, viewed)) }
                    .disabled(controller.isLocked(viewed))
            }
        }
        duplicateButton
        if let viewed {
            Button("Remove from Session", systemImage: "minus.circle") {
                for item in items {
                    controller.detach(item, from: viewed)
                }
            }
            .disabled(controller.isLocked(viewed))
        } else {
            addToSessionMenu
        }
        Divider()
        deleteButton
    }

    @ViewBuilder
    private var duplicateButton: some View {
        let button = Button("Duplicate", systemImage: "plus.square.on.square") {
            for item in items {
                controller.duplicate(item, into: viewed, in: context)
            }
        }
        if let viewed {
            button.disabled(!controller.canAdd(to: viewed))
        } else {
            // Only the table has the shortcut, through the menu bar.
            button.keyboardShortcut("d")
        }
    }

    private var addToSessionMenu: some View {
        Menu("Add to Session", systemImage: "rectangle.stack.badge.plus") {
            ForEach(sessions) { target in
                let containsAll = items.allSatisfy { target.contains($0) }
                Toggle(target.name, isOn: Binding(
                    get: { containsAll },
                    set: { _ in askInterval(.attach(items, target)) }
                ))
                .disabled(containsAll || !controller.canAdd(to: target))
            }
        }
        .disabled(sessions.isEmpty)
    }

    private var deleteButton: some View {
        let button = Button("Delete", systemImage: "trash", role: .destructive) {
            for item in items {
                controller.delete(item, in: context)
            }
        }
        .disabled(!canModify)
        return Group {
            if viewed == nil {
                button.keyboardShortcut(.delete, modifiers: [])
            } else {
                button
            }
        }
    }
}
