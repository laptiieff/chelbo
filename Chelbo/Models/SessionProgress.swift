import Foundation

/// How far a running session has got, derived from its start time.
nonisolated struct SessionProgress: Equatable {
    /// Whole seconds since the session started.
    let elapsed: Int

    init(startedAt: Date, now: Date) {
        // The margin keeps a timer tick that lands a hair early from showing the previous second.
        elapsed = max(0, Int((now.timeIntervalSince(startedAt) + 0.01).rounded(.down)))
    }

    /// Seconds until the next delivery. The full interval right after one.
    func remaining(intervalMinutes: Int) -> Int {
        let period = max(1, intervalMinutes) * 60
        return period - elapsed % period
    }

    /// How much of the current interval has passed, from 0 up to 1.
    func fraction(intervalMinutes: Int) -> Double {
        let period = max(1, intervalMinutes) * 60
        return Double(elapsed % period) / Double(period)
    }

    /// MM:SS below an hour, H:MM:SS from an hour.
    static func format(_ seconds: Int) -> String {
        let minutesAndSeconds = String(format: "%02d:%02d", seconds / 60 % 60, seconds % 60)
        return seconds < 3600 ? minutesAndSeconds : "\(seconds / 3600):\(minutesAndSeconds)"
    }
}
