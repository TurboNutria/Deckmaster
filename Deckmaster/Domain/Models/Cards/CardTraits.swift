/// What the deck rules need to know about a card beyond its name.
nonisolated struct CardTraits: OptionSet, Hashable, Sendable {
    let rawValue: Int

    /// Exempt from the four-copy limit.
    static let basicEnergy = CardTraits(rawValue: 1 << 0)
    /// One per deck, whatever its name.
    static let aceSpec = CardTraits(rawValue: 1 << 1)
    /// One per deck, whatever its name.
    static let radiant = CardTraits(rawValue: 1 << 2)
    /// One copy per name.
    static let prismStar = CardTraits(rawValue: 1 << 3)
    /// A deck needs at least one.
    static let basicPokemon = CardTraits(rawValue: 1 << 4)
}

nonisolated extension CardTraits {
    private enum Constants {
        static let aceSpecRarity = "ACE SPEC Rare"
        static let radiantPrefix = "Radiant "
        static let prismStarSymbol = "◇"
        static let prismStarName = "Prism Star"
        static let basicEnergyType = "Normal"
        static let basicStage = "Basic"
        /// Black & White ACE SPECs, which TCGdex lists as plain Rares. By id,
        /// because names like Computer Search or Master Ball were also printed
        /// earlier as ordinary Trainers.
        static let legacyAceSpecIDs: Set<String> = [
            "bw7-137", "bw7-138", "bw7-139", "bw7-140",
            "bw8-128", "bw8-129", "bw8-130",
            "bw9-107", "bw9-108",
            "bw10-92", "bw10-93", "bw10-94", "bw10-95",
        ]
        /// Normalized names of basic Energy, for cards whose details haven't arrived.
        static let basicEnergyNames = Set(
            ["grass", "fire", "water", "lightning", "psychic", "fighting", "darkness", "metal", "fairy"].map { "\($0) energy" }
        )
    }

    /// Fields as TCGdex gives them. Without details (`category` nil), only
    /// what the name and id tell is known.
    static func of(
        cardID: String,
        name: String,
        category: CardCategory?,
        rarity: String? = nil,
        stage: String? = nil,
        energyType: String? = nil
    ) -> CardTraits {
        var traits: CardTraits = []
        let isBasicEnergy = switch category {
        case .energy: energyType == Constants.basicEnergyType
        case nil: Constants.basicEnergyNames.contains(NameNormalizer.normalize(name))
        case .pokemon, .trainer: false
        }
        if isBasicEnergy { traits.insert(.basicEnergy) }
        if rarity == Constants.aceSpecRarity || Constants.legacyAceSpecIDs.contains(cardID) { traits.insert(.aceSpec) }
        if name.hasPrefix(Constants.radiantPrefix) { traits.insert(.radiant) }
        if name.contains(Constants.prismStarSymbol) || name.contains(Constants.prismStarName) { traits.insert(.prismStar) }
        if category == .pokemon, stage == Constants.basicStage { traits.insert(.basicPokemon) }
        return traits
    }
}
