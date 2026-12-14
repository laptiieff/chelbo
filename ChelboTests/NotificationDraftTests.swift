import Testing
@testable import Chelbo

struct NotificationDraftTests {
    @Test(arguments: ["", "  \n "])
    func blankTitleIsInvalid(title: String) {
        let draft = NotificationDraft(title: title)
        #expect(draft.issues == [.titleRequired])
        #expect(!draft.isValid)
    }

    @Test func titledDraftIsValid() {
        #expect(NotificationDraft(title: "Hi").issues.isEmpty)
    }

    @Test(arguments: [0, -1, 10081])
    func outOfRangeIntervalIsInvalid(minutes: Int) {
        #expect(!IntervalRule.isValid(minutes))
    }

    @Test(arguments: [1, 15, 10080])
    func boundaryIntervalsAreValid(minutes: Int) {
        #expect(IntervalRule.isValid(minutes))
    }
}
