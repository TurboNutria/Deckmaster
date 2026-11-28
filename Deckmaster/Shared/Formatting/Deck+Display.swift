import Foundation

extension Deck {
    /// "Standard · 60 cards".
    var summaryText: String {
        [String(localized: format.title), String(localized: .deckCardCountLabel(cardCount))]
            .joined(separator: TextSeparator.middleDot)
    }
}
