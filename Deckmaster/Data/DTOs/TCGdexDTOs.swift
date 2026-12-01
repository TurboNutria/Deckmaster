import Foundation

// Responses from api.tcgdex.net/v2/en. Only the fields the app uses are decoded;
// pricing and other data are ignored on purpose.

nonisolated struct TCGdexSeriesBrief: Decodable, Sendable {
    var id: String
    var name: String
    var logo: URL?
}

nonisolated struct TCGdexSeries: Decodable, Sendable {
    var id: String
    var name: String
    var logo: URL?
    var releaseDate: String?
    var sets: [TCGdexSetBrief]
}

nonisolated struct TCGdexCardCount: Decodable, Sendable {
    var official: Int
    var total: Int
}

nonisolated struct TCGdexSetBrief: Decodable, Sendable {
    var id: String
    var name: String
    var logo: URL?
    var symbol: URL?
    var cardCount: TCGdexCardCount
}

nonisolated struct TCGdexLegality: Decodable, Sendable {
    var standard: Bool
    var expanded: Bool
}

nonisolated struct TCGdexSet: Decodable, Sendable {
    struct Serie: Decodable, Sendable {
        var id: String
    }

    struct Abbreviation: Decodable, Sendable {
        var official: String?
    }

    var id: String
    var name: String
    var logo: URL?
    var symbol: URL?
    var releaseDate: String?
    var cardCount: TCGdexCardCount
    var legal: TCGdexLegality?
    var serie: Serie
    var abbreviation: Abbreviation?
    var cards: [TCGdexCardBrief]
}

nonisolated struct TCGdexCardBrief: Decodable, Sendable {
    var id: String
    var localId: String
    var name: String
    var image: URL?
}

nonisolated struct TCGdexCard: Decodable, Sendable {
    struct Variants: Decodable, Sendable {
        var normal: Bool?
        var reverse: Bool?
        var holo: Bool?
        var firstEdition: Bool?
        var wPromo: Bool?
    }

    struct Ability: Decodable, Sendable {
        var type: String?
        var name: String
        var effect: String?
    }

    struct Attack: Decodable, Sendable {
        var name: String
        var cost: [String]?
        var effect: String?
        var damage: String?

        enum CodingKeys: String, CodingKey {
            case name, cost, effect, damage
        }

        // TCGdex sends damage as a number (30) or as text ("30+").
        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            name = try container.decode(String.self, forKey: .name)
            cost = try container.decodeIfPresent([String].self, forKey: .cost)
            effect = try container.decodeIfPresent(String.self, forKey: .effect)
            if let number = try? container.decodeIfPresent(Int.self, forKey: .damage) {
                damage = String(number)
            } else {
                damage = try container.decodeIfPresent(String.self, forKey: .damage)
            }
        }
    }

    struct Modifier: Decodable, Sendable {
        var type: String
        var value: String?
    }

    var id: String
    var localId: String
    var name: String
    var image: URL?
    var category: String
    var rarity: String?
    var illustrator: String?
    var regulationMark: String?
    var legal: TCGdexLegality?
    var variants: Variants?
    var hp: Int?
    var types: [String]?
    var stage: String?
    var evolveFrom: String?
    var abilities: [Ability]?
    var attacks: [Attack]?
    var weaknesses: [Modifier]?
    var resistances: [Modifier]?
    var retreat: Int?
    var effect: String?
    var trainerType: String?
    var energyType: String?
}
