import SwiftUI

/// Lets menu commands act on the focused window's content.
extension FocusedValues {
    @Entry var addItemAction: AddItemAction?
}

/// Wraps the closure so it can be stored as a focused value without
/// invalidating dependents on every update. Equality is intentionally
/// constant: the action only captures stable state (model context, selection).
struct AddItemAction: Equatable {
    let perform: () -> Void

    static func == (lhs: Self, rhs: Self) -> Bool { true }
}

struct ItemCommands: Commands {
    @FocusedValue(\.addItemAction) private var addItem

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Item", systemImage: "plus") {
                addItem?.perform()
            }
            .keyboardShortcut("n")
            .disabled(addItem == nil)
        }
    }
}
