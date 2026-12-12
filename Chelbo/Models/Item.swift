import Foundation
import SwiftData

/// Placeholder model that establishes the persistence stack.
/// Replace or rename it with the app's real domain model.
@Model
final class Item {
    var title: String
    var notes: String
    var createdAt: Date

    init(title: String = String(localized: "New Item"), notes: String = "", createdAt: Date = .now) {
        self.title = title
        self.notes = notes
        self.createdAt = createdAt
    }
}
