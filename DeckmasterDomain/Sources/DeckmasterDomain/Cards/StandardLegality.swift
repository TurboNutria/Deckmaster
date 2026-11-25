import Foundation

public enum StandardLegality: Equatable, Sendable {
    case legal
    case notLegal
    /// The card data has no verdict yet, as with brand-new sets.
    case notConfirmed

    /// TCGdex marks the newest set as not legal until it fills in its
    /// regulation mark. A recent card without a mark is not trusted as "not legal".
    public static let recentSetWindow: TimeInterval = 180 * 24 * 60 * 60

    public static func resolve(isLegal: Bool?, regulationMark: String?, setReleaseDate: Date?, now: Date) -> StandardLegality {
        switch isLegal {
        case true?:
            return .legal
        case nil:
            return .notConfirmed
        case false?:
            guard regulationMark == nil, let setReleaseDate else { return .notLegal }
            return now.timeIntervalSince(setReleaseDate) < recentSetWindow ? .notConfirmed : .notLegal
        }
    }
}
