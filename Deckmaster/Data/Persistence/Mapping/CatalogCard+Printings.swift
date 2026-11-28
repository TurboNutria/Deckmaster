extension CatalogCard {
    /// Whether `other` is another printing that plays as this card: Trainers
    /// and Energy by name, Pokémon also by attacks and abilities, which need
    /// both cards' details.
    nonisolated func isPrinting(of other: CatalogCard) -> Bool {
        guard cardID != other.cardID, normalizedName == other.normalizedName else { return false }
        switch category {
        case .trainer?, .energy?:
            return true
        case .pokemon?:
            guard let functionalKey else { return false }
            return functionalKey == other.functionalKey
        case nil:
            return false
        }
    }
}
