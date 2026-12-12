import SwiftUI

/// Lets menu commands act on the focused window's content.
extension FocusedValues {
    @Entry var newNotificationAction: NewNotificationAction?
}

/// Wraps the closure so it can be stored as a focused value without
/// invalidating dependents on every update. Equality is intentionally
/// constant: the action only captures stable state.
struct NewNotificationAction: Equatable {
    let perform: () -> Void

    static func == (lhs: Self, rhs: Self) -> Bool { true }
}

struct NotificationCommands: Commands {
    @FocusedValue(\.newNotificationAction) private var newNotification

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Notification", systemImage: "plus") {
                newNotification?.perform()
            }
            .keyboardShortcut("n")
            .disabled(newNotification == nil)
        }
    }
}
