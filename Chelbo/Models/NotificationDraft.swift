import Foundation

/// Editable values for creating or editing a notification, with validation
/// shared by both flows.
nonisolated struct NotificationDraft: Equatable {
    var title = ""
    var message = ""

    enum Issue: Equatable {
        case titleRequired

        var message: String {
            switch self {
            case .titleRequired:
                String(localized: "Enter a name.")
            }
        }
    }

    var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isValid: Bool { !trimmedTitle.isEmpty }
    var issues: [Issue] { isValid ? [] : [.titleRequired] }
}
