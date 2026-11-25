import Foundation

nonisolated enum TCGdexDate {
    /// TCGdex dates are plain days: "2023-06-09".
    static func parse(_ text: String?) -> Date? {
        guard let text else { return nil }
        return try? Date(text, strategy: .iso8601.year().month().day())
    }
}
