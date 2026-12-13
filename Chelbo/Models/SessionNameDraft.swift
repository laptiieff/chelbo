import Foundation

/// An entered session name, with validation shared by create and rename.
nonisolated struct SessionNameDraft: Equatable {
    var name = ""
    /// Names of every other session (when renaming, excluding the renamed one).
    var otherNames: [String] = []

    enum Issue: Equatable {
        case nameRequired
        case nameTaken

        var message: String {
            switch self {
            case .nameRequired:
                String(localized: "Enter a name.")
            case .nameTaken:
                String(localized: "Another session already has this name.")
            }
        }
    }

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var issue: Issue? {
        let candidate = trimmedName
        if candidate.isEmpty { return .nameRequired }
        if otherNames.contains(where: { $0.caseInsensitiveCompare(candidate) == .orderedSame }) {
            return .nameTaken
        }
        return nil
    }

    var isValid: Bool { issue == nil }
}
