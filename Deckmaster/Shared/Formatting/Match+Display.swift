import Foundation

extension Match {
    /// "vs Dragapult", or the result when the opponent wasn't noted.
    var opponentTitle: String {
        guard let opponent = opponentArchetypeName else { return String(localized: result.title) }
        return String(localized: .playVersusLabel(opponent))
    }

    /// "Nov 24 · Zekrom".
    var dateAndDeckText: String {
        [date.formatted(.dateTime.month(.abbreviated).day()), deckName.isEmpty ? nil : deckName]
            .compactMap(\.self)
            .joined(separator: TextSeparator.middleDot)
    }
}

extension Tournament {
    /// "Oct 19 · Zekrom".
    var dateAndDeckText: String {
        [date.formatted(.dateTime.month(.abbreviated).day()), deckName.isEmpty ? nil : deckName]
            .compactMap(\.self)
            .joined(separator: TextSeparator.middleDot)
    }
}
