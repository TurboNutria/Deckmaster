import Foundation

/// What sorting a binder needs to know about one of its cards.
nonisolated struct BinderSlot: Hashable, Sendable {
    var cardID: String
    var setID: String

    /// TCGdex card ids are "<set id>-<number>".
    var number: CardNumber {
        let prefix = setID + "-"
        return CardNumber(cardID.hasPrefix(prefix) ? String(cardID.dropFirst(prefix.count)) : cardID)
    }
}
