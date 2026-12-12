import Testing
@testable import Chelbo

struct NotificationDraftTests {
    @Test func emptyTitleIsInvalid() {
        let draft = NotificationDraft(title: "", intervalMinutes: 5)
        #expect(draft.issues == [.titleRequired])
        #expect(!draft.isValid)
    }

    @Test func whitespaceTitleIsInvalid() {
        #expect(!NotificationDraft(title: "  \n ", intervalMinutes: 5).isTitleValid)
    }

    @Test(arguments: [0, -1, 10081])
    func outOfRangeIntervalIsInvalid(minutes: Int) {
        let draft = NotificationDraft(title: "Hi", intervalMinutes: minutes)
        #expect(draft.issues == [.intervalOutOfRange])
    }

    @Test(arguments: [1, 15, 10080])
    func boundaryIntervalsAreValid(minutes: Int) {
        #expect(NotificationDraft(title: "Hi", intervalMinutes: minutes).isValid)
    }

    @Test func bothIssuesReported() {
        #expect(NotificationDraft(title: "", intervalMinutes: 0).issues == [.titleRequired, .intervalOutOfRange])
    }
}
