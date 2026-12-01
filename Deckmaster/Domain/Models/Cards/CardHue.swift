/// The colour a card's page takes: its energy type, or for Trainers the kind
/// printed on its banner. Parses TCGdex's English strings.
nonisolated enum CardHue: CaseIterable, Sendable {
    case grass
    case fire
    case water
    case lightning
    case psychic
    case fighting
    case darkness
    case metal
    case dragon
    case fairy
    case colorless
    case item
    case supporter
    case stadium
    case tool

    init?(energyType: String) {
        switch energyType {
        case "Grass": self = .grass
        case "Fire": self = .fire
        case "Water": self = .water
        case "Lightning": self = .lightning
        case "Psychic": self = .psychic
        case "Fighting": self = .fighting
        case "Darkness": self = .darkness
        case "Metal": self = .metal
        case "Dragon": self = .dragon
        case "Fairy": self = .fairy
        case "Colorless": self = .colorless
        default: return nil
        }
    }

    init?(trainerType: String) {
        switch trainerType {
        case "Item": self = .item
        case "Supporter": self = .supporter
        case "Stadium": self = .stadium
        case "Tool": self = .tool
        default: return nil
        }
    }

    /// Pokémon and basic Energy take their first type; Trainers their kind.
    /// Special Energy, unknown kinds and cards without details are colorless.
    static func resolve(category: CardCategory?, types: [String], trainerType: String?) -> CardHue {
        switch category {
        case .trainer?:
            trainerType.flatMap(CardHue.init(trainerType:)) ?? .colorless
        case .pokemon?, .energy?:
            types.first.flatMap(CardHue.init(energyType:)) ?? .colorless
        case nil:
            .colorless
        }
    }
}

extension CardHue {
    /// The hue most of these cards share, so a group of cards can take one
    /// colour. Colorless only counts when nothing else does, ties go to the
    /// earliest card, and no cards gives nil.
    nonisolated static func dominant(among hues: [CardHue]) -> CardHue? {
        let coloured = hues.filter { $0 != .colorless }
        guard !coloured.isEmpty else { return hues.first }
        let counts = coloured.reduce(into: [CardHue: Int]()) { $0[$1, default: 0] += 1 }
        let highest = counts.values.max() ?? .zero
        return coloured.first { counts[$0] == highest }
    }
}
