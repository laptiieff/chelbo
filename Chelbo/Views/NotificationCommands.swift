import SwiftUI

/// Lets menu commands act on the focused window's content.
extension FocusedValues {
    @Entry var newNotificationAction: NewNotificationAction?
    @Entry var newSessionAction: NewSessionAction?
    @Entry var duplicateAction: DuplicateAction?
}

/// Wraps the closure so it can be stored as a focused value without
/// invalidating dependents on every update. Equality covers only what the
/// closure captured that can change: the target session.
struct NewNotificationAction: Equatable {
    let sessionID: UUID?
    let perform: () -> Void

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.sessionID == rhs.sessionID }
}

/// Equality is intentionally constant: the action only captures stable state.
struct NewSessionAction: Equatable {
    let perform: () -> Void

    static func == (lhs: Self, rhs: Self) -> Bool { true }
}

struct DuplicateAction: Equatable {
    let ids: [UUID]
    let perform: () -> Void

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.ids == rhs.ids }
}

struct NotificationCommands: Commands {
    @FocusedValue(\.newNotificationAction) private var newNotification
    @FocusedValue(\.newSessionAction) private var newSession
    @FocusedValue(\.duplicateAction) private var duplicate

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Notification", systemImage: "plus") {
                newNotification?.perform()
            }
            .keyboardShortcut("n")
            .disabled(newNotification == nil)

            Button("New Session", systemImage: "rectangle.stack.badge.plus") {
                newSession?.perform()
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
            .disabled(newSession == nil)
        }
        CommandGroup(after: .pasteboard) {
            Button("Duplicate", systemImage: "plus.square.on.square") {
                duplicate?.perform()
            }
            .keyboardShortcut("d")
            .disabled(duplicate == nil)
        }
        SidebarCommands()
    }
}
