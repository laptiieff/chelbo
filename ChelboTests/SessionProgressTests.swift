import Foundation
import Testing
@testable import Chelbo

struct SessionProgressTests {
    private let start = Date(timeIntervalSince1970: 1_000)

    private func progress(after seconds: TimeInterval) -> SessionProgress {
        SessionProgress(startedAt: start, now: start.addingTimeInterval(seconds))
    }

    @Test func partwayThroughAnInterval() {
        let progress = progress(after: 27 * 60 + 18)
        #expect(SessionProgress.format(progress.elapsed) == "27:18")
        #expect(SessionProgress.format(progress.remaining(intervalMinutes: 20)) == "12:42")
        #expect(SessionProgress.format(progress.remaining(intervalMinutes: 10)) == "02:42")
        #expect(progress.fraction(intervalMinutes: 20) == 0.365)
    }

    @Test(arguments: [(seconds: 0, text: "00:00"), (seconds: 3599, text: "59:59"), (seconds: 3600, text: "1:00:00"), (seconds: 3723, text: "1:02:03")])
    func formatsDurations(seconds: Int, text: String) {
        #expect(SessionProgress.format(seconds) == text)
    }

    @Test func countdownRestartsAtEachDelivery() {
        #expect(progress(after: 59).remaining(intervalMinutes: 1) == 1)
        #expect(progress(after: 60).remaining(intervalMinutes: 1) == 60)
        #expect(progress(after: 60).fraction(intervalMinutes: 1) == 0)
        #expect(progress(after: 119.995).remaining(intervalMinutes: 1) == 60)
    }

    @Test func clockSteppingBackCountsAsNothingElapsed() {
        let progress = progress(after: -30)
        #expect(progress.elapsed == 0)
        #expect(progress.remaining(intervalMinutes: 5) == 300)
    }
}
