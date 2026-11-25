import DeckmasterDomain

extension OwnedCard {
    /// TCGdex card ids are "<set id>-<number>", so the number need not be copied.
    nonisolated var localID: String {
        let prefix = setID + "-"
        return cardID.hasPrefix(prefix) ? String(cardID.dropFirst(prefix.count)) : cardID
    }

    nonisolated var progressEntry: SetProgress.Entry {
        SetProgress.Entry(cardID: cardID, setID: setID, number: localID, addedAt: addedAt)
    }
}
