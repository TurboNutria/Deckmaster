import Foundation
import SwiftData
import DeckmasterDomain

extension SchemaV1 {
    /// One printing of a card.
    ///
    /// The index fields are filled for every card on first launch. The detail
    /// fields stay empty until the card is opened, scanned or added, and the
    /// functional key is computed from them.
    @Model nonisolated final class CatalogCard {
        #Index<CatalogCard>([\.cardID], [\.normalizedName], [\.setID, \.numberKey], [\.functionalKey])

        // Index
        var cardID: String = ""
        var setID: String = ""
        /// The number as TCGdex stores it: "001", "SM217", "TG01".
        var localID: String = ""
        /// `CardNumber.key`, for matching numbers written differently.
        var numberKey: String = ""
        /// Position in the set's own card list, which is collector-number order.
        var sortIndex: Int = 0
        var name: String = ""
        var normalizedName: String = ""
        /// Without quality or extension; the image cache adds them.
        var imageBaseURL: URL?

        // Details
        /// Nil until details are downloaded. They are refreshed when old,
        /// because legality changes with each rotation.
        var detailsFetchedAt: Date?
        var categoryRaw: String?
        var rarity: String?
        var illustrator: String?
        var regulationMark: String?
        var isStandardLegal: Bool?
        var isExpandedLegal: Bool?
        var variantsRaw: [String] = []
        var functionalKey: String?

        // Pokémon
        var hp: Int?
        var types: [String] = []
        var stage: String?
        var evolvesFrom: String?
        var abilities: [CardAbility] = []
        var attacks: [CardAttack] = []
        var weaknesses: [TypeModifier] = []
        var resistances: [TypeModifier] = []
        var retreatCost: Int?

        // Trainer and Energy
        var effect: String?
        var trainerType: String?
        var energyType: String?

        init(cardID: String, setID: String, localID: String, name: String, sortIndex: Int) {
            self.cardID = cardID
            self.setID = setID
            self.localID = localID
            self.numberKey = CardNumber(localID).key
            self.name = name
            self.normalizedName = NameNormalizer.normalize(name)
            self.sortIndex = sortIndex
        }

        var category: CardCategory? {
            categoryRaw.flatMap(CardCategory.init(rawValue:))
        }

        var variants: [CardVariant] {
            variantsRaw.compactMap(CardVariant.init(rawValue:))
        }
    }
}
