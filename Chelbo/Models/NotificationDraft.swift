import Foundation

/// Editable values for creating or editing a notification, with validation
/// shared by both flows.
nonisolated struct NotificationDraft: Equatable {
    static let intervalRange = 1...10080

    var title = ""
    var message = ""
    var intervalMinutes = 15

    enum Issue: Equatable {
        case titleRequired
        case intervalOutOfRange

        var message: String {
            switch self {
            case .titleRequired:
                String(localized: "Enter a title.")
            case .intervalOutOfRange:
                String(localized: "The interval must be a whole number of minutes from 1 to 10,080.")
            }
        }
    }

    var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isTitleValid: Bool { !trimmedTitle.isEmpty }
    var isIntervalValid: Bool { Self.intervalRange.contains(intervalMinutes) }
    var isValid: Bool { isTitleValid && isIntervalValid }

    var issues: [Issue] {
        var result: [Issue] = []
        if !isTitleValid { result.append(.titleRequired) }
        if !isIntervalValid { result.append(.intervalOutOfRange) }
        return result
    }
}
