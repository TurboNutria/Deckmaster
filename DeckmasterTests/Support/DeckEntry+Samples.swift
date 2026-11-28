@testable import Deckmaster

/// Detailed, legal deck entries with the functional keys the catalog would compute.
nonisolated extension DeckEntry {
    static func pokemon(_ name: String, _ count: Int, id: String? = nil, basic: Bool = true, traits: CardTraits = []) -> DeckEntry {
        DeckEntry(
            cardID: id ?? "p-\(name)", name: name, count: count, category: .pokemon,
            functionalKey: .pokemon(name: name, abilities: [], attacks: ["\(name) attack"]),
            traits: basic ? traits.union(.basicPokemon) : traits,
            standardLegality: .legal, expandedLegality: .legal
        )
    }

    static func trainer(_ name: String, _ count: Int, id: String? = nil, traits: CardTraits = [], standard: CardLegality = .legal) -> DeckEntry {
        DeckEntry(
            cardID: id ?? "t-\(name)", name: name, count: count, category: .trainer,
            functionalKey: .trainer(name: name), traits: traits,
            standardLegality: standard, expandedLegality: .legal
        )
    }

    static func basicEnergy(_ name: String, _ count: Int, id: String? = nil) -> DeckEntry {
        DeckEntry(
            cardID: id ?? "e-\(name)", name: name, count: count, category: .energy,
            functionalKey: .energy(name: name), traits: .basicEnergy,
            standardLegality: .legal, expandedLegality: .legal
        )
    }
}
