import Foundation

/// What makes an interval acceptable, wherever one is asked for.
nonisolated enum IntervalRule {
    static let range = 1...10080
    static let defaultMinutes = 15

    static var message: String {
        String(localized: "The interval must be a whole number of minutes from 1 to 10,080.")
    }

    static func isValid(_ minutes: Int) -> Bool { range.contains(minutes) }
}
