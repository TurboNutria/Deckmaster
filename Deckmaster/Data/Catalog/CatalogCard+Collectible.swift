import DeckmasterDomain

extension CatalogCard {
    nonisolated var collectible: CollectibleCard {
        CollectibleCard(cardID: cardID, setID: setID, name: name, functionalKey: functionalKey.map(FunctionalKey.init(rawValue:)))
    }

    /// As printed at the bottom of the card: "011/103", or just "TG01".
    nonisolated func printedNumber(officialCount: Int) -> String {
        guard CardNumber(localID).prefix.isEmpty, officialCount > 0 else { return localID }
        return "\(localID)/\(officialCount)"
    }
}
