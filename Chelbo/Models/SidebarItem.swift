import Foundation

/// What the sidebar has selected, stored as a string across launches.
nonisolated enum SidebarItem: Hashable {
    case allNotifications
    case session(UUID)

    private static let allValue = "all"

    var storedValue: String {
        switch self {
        case .allNotifications: Self.allValue
        case .session(let id): id.uuidString
        }
    }

    /// The stored item. A missing or stale value falls back to the first of
    /// `sessionIDs`, or to all notifications when there are none.
    static func resolve(_ stored: String, sessionIDs: [UUID]) -> SidebarItem {
        if stored == allValue { return .allNotifications }
        if let id = UUID(uuidString: stored), sessionIDs.contains(id) { return .session(id) }
        return sessionIDs.first.map(SidebarItem.session) ?? .allNotifications
    }
}
