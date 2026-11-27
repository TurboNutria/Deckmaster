import Foundation

nonisolated extension TimeInterval {
    private static let secondsPerDay: TimeInterval = 24 * 60 * 60

    static func days(_ count: Double) -> TimeInterval {
        count * secondsPerDay
    }
}
