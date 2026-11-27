/// Identifies every printing of the same card, so owning any reprint counts.
///
/// Trainers and Energy are the same card when their names match.
/// Pokémon also need the same abilities and attacks: "Pikachu" from two sets
/// is only interchangeable if it does the same thing.
///
/// The raw value is persisted and compared across stores, so its format must
/// stay stable: `category:name[|abilities|attacks]`.
nonisolated struct FunctionalKey: RawRepresentable, Hashable, Codable, Sendable {
    let rawValue: String

    init(rawValue: String) {
        self.rawValue = rawValue
    }

    static func pokemon(name: String, abilities: [String], attacks: [String]) -> FunctionalKey {
        let abilities = abilities.map(NameNormalizer.normalize).joined(separator: ";")
        let attacks = attacks.map(NameNormalizer.normalize).joined(separator: ";")
        return make(.pokemon, name: name, extra: [abilities, attacks])
    }

    static func trainer(name: String) -> FunctionalKey {
        make(.trainer, name: name)
    }

    static func energy(name: String) -> FunctionalKey {
        make(.energy, name: name)
    }

    private static func make(_ category: CardCategory, name: String, extra: [String] = []) -> FunctionalKey {
        let parts = ["\(category.rawValue):\(NameNormalizer.normalize(name))"] + extra
        return FunctionalKey(rawValue: parts.joined(separator: "|"))
    }
}
