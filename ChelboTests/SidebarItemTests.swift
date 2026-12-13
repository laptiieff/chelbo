import Foundation
import Testing
@testable import Chelbo

struct SidebarItemTests {
    private let first = UUID()
    private let second = UUID()

    @Test func storedValueRoundTrips() {
        for item in [SidebarItem.allNotifications, .session(second)] {
            #expect(SidebarItem.resolve(item.storedValue, sessionIDs: [first, second]) == item)
        }
    }

    // Also covers the value written before the sidebar existed: a bare session id.
    @Test func sessionIDIsAStoredSession() {
        #expect(SidebarItem.resolve(second.uuidString, sessionIDs: [first, second]) == .session(second))
    }

    @Test(arguments: ["", "nonsense", UUID().uuidString])
    func missingOrStaleValueFallsBackToTheFirstSession(stored: String) {
        #expect(SidebarItem.resolve(stored, sessionIDs: [first, second]) == .session(first))
        #expect(SidebarItem.resolve(stored, sessionIDs: []) == .allNotifications)
    }
}
