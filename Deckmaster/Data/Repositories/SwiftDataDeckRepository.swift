import Foundation
import SwiftData

final class SwiftDataDeckRepository: DeckRepository {
    private enum Constants {
        static let firstVersionNumber = 1
    }

    private let context: ModelContext
    private let now: () -> Date

    init(context: ModelContext, now: @escaping () -> Date = { .now }) {
        self.context = context
        self.now = now
    }

    func createDeck(name: String, format: GameFormat, heroCardID: String?, cards: [DeckEntry]) throws -> UUID {
        let deck = Deck(name: name, format: format)
        deck.heroCardID = heroCardID
        deck.createdAt = now()
        deck.updatedAt = deck.createdAt
        context.insert(deck)
        addVersion(Constants.firstVersionNumber, with: cards, to: deck)
        try context.save()
        return deck.uuid
    }

    func saveList(_ cards: [DeckEntry], deckID: UUID, replacements: [String: String]) throws -> VersionSaveAction {
        let deck = try deck(deckID)
        guard let current = deck.currentVersion else {
            addVersion(Constants.firstVersionNumber, with: cards, to: deck)
            deck.updatedAt = now()
            try context.save()
            return .createVersion(number: Constants.firstVersionNumber)
        }

        let action = VersioningPolicy.action(
            saving: cards,
            over: current.sortedCards.map(\.listEntry),
            currentNumber: current.number,
            currentMatchCount: current.matchCount
        )
        switch action {
        case .nothingChanged:
            return action
        case .updateCurrentVersion:
            for card in current.cards ?? [] { context.delete(card) }
            fill(current, with: cards)
        case .createVersion(let number):
            addVersion(number, with: cards, to: deck)
        }
        keepArtwork(of: deck, in: cards, replacements: replacements)
        deck.updatedAt = now()
        try context.save()
        return action
    }

    func updateSettings(_ settings: DeckSettings, deckID: UUID) throws {
        let deck = try deck(deckID)
        deck.name = settings.name
        deck.format = settings.format
        deck.archetypeID = settings.archetypeID
        deck.heroCardID = settings.heroCardID
        deck.backgroundCardID = settings.backgroundCardID
        deck.updatedAt = now()
        try context.save()
    }

    func setArchived(_ isArchived: Bool, deckID: UUID) throws {
        try deck(deckID).isArchived = isArchived
        try context.save()
    }

    func deleteDeck(deckID: UUID) throws {
        context.delete(try deck(deckID))
        try context.save()
    }

    func createArchetype(name: String, iconCardID: String?) throws -> String {
        let archetype = CustomArchetype(name: name)
        archetype.iconCardID = iconCardID
        archetype.createdAt = now()
        context.insert(archetype)
        try context.save()
        return archetype.archetypeID
    }

    // MARK: Helpers

    private func deck(_ uuid: UUID) throws -> Deck {
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let deck = try context.fetch(descriptor).first else { throw DeckRepositoryError.deckNotFound }
        return deck
    }

    private func addVersion(_ number: Int, with cards: [DeckEntry], to deck: Deck) {
        let version = DeckVersion(number: number)
        version.createdAt = now()
        context.insert(version)
        version.deck = deck
        fill(version, with: cards)
    }

    private func keepArtwork(of deck: Deck, in cards: [DeckEntry], replacements: [String: String]) {
        let cardIDs = Set(cards.map(\.cardID))
        if let hero = deck.heroCardID, !cardIDs.contains(hero) {
            deck.heroCardID = replacements[hero].flatMap { cardIDs.contains($0) ? $0 : nil } ?? HeroCardSuggestion.pick(from: cards)
        }
        if let background = deck.backgroundCardID, !cardIDs.contains(background) {
            deck.backgroundCardID = replacements[background].flatMap { cardIDs.contains($0) ? $0 : nil }
        }
    }

    /// One row per printing, in list order.
    private func fill(_ version: DeckVersion, with entries: [DeckEntry]) {
        var rows: [String: DeckCard] = [:]
        for entry in entries where entry.count > 0 {
            if let row = rows[entry.cardID] {
                row.count += entry.count
                continue
            }
            let row = DeckCard(cardID: entry.cardID, name: entry.name, count: entry.count, position: rows.count)
            row.functionalKey = entry.functionalKey?.rawValue
            row.section = entry.category
            context.insert(row)
            row.version = version
            rows[entry.cardID] = row
        }
    }
}
