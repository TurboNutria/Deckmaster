import Foundation
import DeckmasterDomain

extension CatalogCard {
    nonisolated func updateIndex(from dto: TCGdexCardBrief, sortIndex: Int) {
        localID = dto.localId
        numberKey = CardNumber(dto.localId).key
        name = dto.name
        normalizedName = NameNormalizer.normalize(dto.name)
        imageBaseURL = dto.image
        self.sortIndex = sortIndex
    }

    nonisolated func updateDetails(from dto: TCGdexCard, fetchedAt: Date) {
        name = dto.name
        normalizedName = NameNormalizer.normalize(dto.name)
        imageBaseURL = dto.image ?? imageBaseURL
        categoryRaw = Self.category(from: dto.category)?.rawValue
        rarity = dto.rarity
        illustrator = dto.illustrator
        regulationMark = dto.regulationMark
        isStandardLegal = dto.legal?.standard
        isExpandedLegal = dto.legal?.expanded
        variantsRaw = Self.variants(from: dto.variants).map(\.rawValue)
        hp = dto.hp
        types = dto.types ?? []
        stage = dto.stage
        evolvesFrom = dto.evolveFrom
        abilities = (dto.abilities ?? []).map {
            CardAbility(name: $0.name, kind: $0.type ?? "Ability", effect: $0.effect ?? "")
        }
        attacks = (dto.attacks ?? []).map {
            CardAttack(name: $0.name, cost: $0.cost ?? [], damage: $0.damage, effect: $0.effect)
        }
        weaknesses = (dto.weaknesses ?? []).map { TypeModifier(type: $0.type, value: $0.value ?? "") }
        resistances = (dto.resistances ?? []).map { TypeModifier(type: $0.type, value: $0.value ?? "") }
        retreatCost = dto.retreat
        effect = dto.effect
        trainerType = dto.trainerType
        energyType = dto.energyType
        functionalKey = computedFunctionalKey()?.rawValue
        detailsFetchedAt = fetchedAt
    }

    nonisolated func computedFunctionalKey() -> FunctionalKey? {
        switch category {
        case .pokemon: .pokemon(name: name, abilities: abilities.map(\.name), attacks: attacks.map(\.name))
        case .trainer: .trainer(name: name)
        case .energy: .energy(name: name)
        case nil: nil
        }
    }

    private nonisolated static func category(from text: String) -> CardCategory? {
        switch text {
        case "Pokemon", "Pokémon": .pokemon
        case "Trainer": .trainer
        case "Energy": .energy
        default: nil
        }
    }

    private nonisolated static func variants(from dto: TCGdexCard.Variants?) -> [CardVariant] {
        guard let dto else { return [] }
        let flags: [(Bool?, CardVariant)] = [
            (dto.normal, .normal), (dto.holo, .holo), (dto.reverse, .reverse),
            (dto.firstEdition, .firstEdition), (dto.wPromo, .promo),
        ]
        return flags.filter { $0.0 == true }.map(\.1)
    }
}
