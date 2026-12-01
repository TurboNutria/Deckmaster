import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SwiftDataDeckRepositoryTests {
    private let container: ModelContainer
    private let context: ModelContext
    private let clock = LockedBox(Date(timeIntervalSince1970: 1_000))
    let repository: SwiftDataDeckRepository

    private let list: [DeckEntry] = [.pokemon("Dreepy", 4, id: "sv06-128"), .trainer("Iono", 4, id: "sv02-185"), .basicEnergy("Psychic Energy", 8, id: "sve-5")]

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        context = ModelContext(container)
        let clock = clock
        repository = SwiftDataDeckRepository(context: context, now: { clock.value })
    }

    @Test func aNewDeckStartsWithVersionOneInListOrder() throws {
        let id = try repository.createDeck(name: "Dragapult", format: .standard, cards: list)

        let deck = try fetchDeck(id)
        #expect(deck.name == "Dragapult")
        #expect(deck.format == .standard)
        #expect(deck.versions?.count == 1)
        let version = try #require(deck.currentVersion)
        #expect(version.number == 1)
        #expect(version.sortedCards.map(\.cardID) == ["sv06-128", "sv02-185", "sve-5"])
        #expect(version.sortedCards.map(\.section) == [.pokemon, .trainer, .energy])
        #expect(version.sortedCards[1].functionalKey == "trainer:iono")
    }

    @Test func theHeroCardIsSaved() throws {
        let id = try repository.createDeck(name: "Dragapult", format: .standard, heroCardID: "sv06-128", cards: list)
        #expect(try fetchDeck(id).heroCardID == "sv06-128")
    }

    @Test func repeatedPrintingsBecomeOneRow() throws {
        let id = try repository.createDeck(name: "Iono", format: .standard, cards: [.trainer("Iono", 2, id: "sv02-185"), .trainer("Iono", 2, id: "sv02-185")])
        #expect(try fetchDeck(id).currentVersion?.sortedCards.map(\.count) == [4])
    }

    @Test func editingAnUnplayedListRewritesTheCurrentVersion() throws {
        let id = try repository.createDeck(name: "Dragapult", format: .standard, cards: list)
        clock.value = Date(timeIntervalSince1970: 2_000)

        let action = try repository.saveList(list + [.trainer("Arven", 2, id: "sv01-166")], deckID: id)

        let deck = try fetchDeck(id)
        #expect(action == .updateCurrentVersion)
        #expect(deck.versions?.count == 1)
        #expect(deck.currentVersion?.sortedCards.map(\.cardID).last == "sv01-166")
        #expect(try context.fetchCount(FetchDescriptor<DeckCard>()) == 4, "The old rows are deleted, not left behind")
        #expect(deck.updatedAt == clock.value)
    }

    @Test func savingTheSameListTouchesNothing() throws {
        let id = try repository.createDeck(name: "Dragapult", format: .standard, cards: list)
        clock.value = Date(timeIntervalSince1970: 2_000)

        #expect(try repository.saveList(list.reversed(), deckID: id) == .nothingChanged)
        #expect(try fetchDeck(id).updatedAt == Date(timeIntervalSince1970: 1_000))
    }

    @Test func settingsAreSaved() throws {
        let id = try repository.createDeck(name: "Draft", format: .standard, cards: list)
        let archetype = try repository.createArchetype(name: "Dragapult Box", iconCardID: "sv06-130")

        try repository.updateSettings(DeckSettings(name: "Dragapult", format: .expanded, archetypeID: archetype, heroCardID: "sv06-130", backgroundCardID: nil), deckID: id)

        let deck = try fetchDeck(id)
        #expect(deck.name == "Dragapult")
        #expect(deck.format == .expanded)
        #expect(deck.archetypeID == archetype)
        #expect(deck.heroCardID == "sv06-130")
        #expect(archetype.hasPrefix(CustomArchetype.idPrefix))
    }

    @Test func archivingKeepsTheDeck() throws {
        let id = try repository.createDeck(name: "Old", format: .standard, cards: list)
        try repository.setArchived(true, deckID: id)
        #expect(try fetchDeck(id).isArchived)
    }

    @Test func favoritingADeckCanBeUndone() throws {
        let id = try repository.createDeck(name: "Main", format: .standard, cards: list)
        #expect(try !fetchDeck(id).isFavorite)
        try repository.setFavorite(true, deckID: id)
        #expect(try fetchDeck(id).isFavorite)
        try repository.setFavorite(false, deckID: id)
        #expect(try !fetchDeck(id).isFavorite)
    }

    @Test func deletingADeckDeletesItsVersionsAndCards() throws {
        let id = try repository.createDeck(name: "Gone", format: .standard, cards: list)
        try repository.deleteDeck(deckID: id)

        #expect(try context.fetchCount(FetchDescriptor<Deck>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<DeckVersion>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<DeckCard>()) == 0)
    }

    @Test func aMissingDeckIsReported() {
        #expect(throws: DeckRepositoryError.deckNotFound) {
            try repository.saveList(list, deckID: UUID())
        }
    }

    @Test func theHeroFollowsItsReplacement() throws {
        let id = try repository.createDeck(name: "Dragapult", format: .standard, heroCardID: "sv06-128", cards: list)
        let deck = try fetchDeck(id)
        deck.backgroundCardID = "sv06-128"
        var draft = DeckListDraft(list)
        draft.replace("sv06-128", with: .pokemon("Dreepy", 1, id: "sv08-086"))

        try repository.saveList(draft.entries, deckID: id, replacements: ["sv06-128": "sv08-086"])

        #expect(try fetchDeck(id).heroCardID == "sv08-086")
        #expect(try fetchDeck(id).backgroundCardID == "sv08-086")
    }

    @Test func aRemovedHeroFallsBackToASuggestionAndTheBackgroundToNone() throws {
        let id = try repository.createDeck(name: "Dragapult", format: .standard, heroCardID: "sv06-128", cards: list + [.pokemon("Budew", 2, id: "me02.5-016")])
        try fetchDeck(id).backgroundCardID = "sv06-128"

        try repository.saveList(list.filter { $0.cardID != "sv06-128" } + [.pokemon("Budew", 2, id: "me02.5-016")], deckID: id)

        #expect(try fetchDeck(id).heroCardID == "me02.5-016")
        #expect(try fetchDeck(id).backgroundCardID == nil)
    }

    @Test func editingAPlayedListStartsANewVersionAndTheMatchStaysOnTheOld() throws {
        let id = try repository.createDeck(name: "Dragapult", format: .standard, cards: list)
        let played = try #require(try fetchDeck(id).currentVersion)
        let match = Match(date: clock.value, result: .win)
        context.insert(match)
        match.version = played
        try context.save()

        let action = try repository.saveList(list + [.trainer("Arven", 2, id: "sv01-166")], deckID: id)

        let deck = try fetchDeck(id)
        #expect(action == .createVersion(number: 2))
        #expect(deck.currentVersion?.number == 2)
        #expect(deck.currentVersion?.matchCount == 0)
        #expect(match.version?.number == 1)
        #expect(match.version?.sortedCards.map(\.cardID) == list.map(\.cardID))
    }

    @Test func renamingAnArchetypeRenamesItsMatchesToo() throws {
        let id = try repository.createArchetype(name: "Pult", iconCardID: nil)
        let match = try opponentMatch(id, name: "Pult")

        try repository.renameArchetype(id, to: "Dragapult Box")

        #expect(try context.fetch(FetchDescriptor<CustomArchetype>()).map(\.name) == ["Dragapult Box"])
        #expect(match.opponentArchetypeName == "Dragapult Box")
    }

    @Test func mergingMovesDecksAndMatchesToTheOtherArchetype() throws {
        let source = try repository.createArchetype(name: "Pult", iconCardID: nil)
        context.insert(CachedArchetype(archetypeID: "dragapult-ex", name: "Dragapult"))
        let deckID = try repository.createDeck(name: "Dragapult", format: .standard, cards: list)
        try fetchDeck(deckID).archetypeID = source
        let match = try opponentMatch(source, name: "Pult")

        try repository.mergeArchetype(source, into: "dragapult-ex")

        #expect(try fetchDeck(deckID).archetypeID == "dragapult-ex")
        #expect(match.opponentArchetypeID == "dragapult-ex")
        #expect(match.opponentArchetypeName == "Dragapult")
        #expect(try context.fetchCount(FetchDescriptor<CustomArchetype>()) == 0)
    }

    @Test func mergingIntoAMissingArchetypeChangesNothing() throws {
        let source = try repository.createArchetype(name: "Pult", iconCardID: nil)
        #expect(throws: DeckRepositoryError.archetypeNotFound) { try repository.mergeArchetype(source, into: "nope") }
        #expect(try context.fetchCount(FetchDescriptor<CustomArchetype>()) == 1)
    }

    @Test func deletingAnArchetypeClearsDecksButMatchesKeepItsName() throws {
        let id = try repository.createArchetype(name: "Pult", iconCardID: nil)
        let deckID = try repository.createDeck(name: "Dragapult", format: .standard, cards: list)
        try fetchDeck(deckID).archetypeID = id
        let match = try opponentMatch(id, name: "Pult")

        try repository.deleteArchetype(id)

        #expect(try fetchDeck(deckID).archetypeID == nil)
        #expect(match.opponentArchetypeName == "Pult")
        #expect(try context.fetchCount(FetchDescriptor<CustomArchetype>()) == 0)
    }

    private func opponentMatch(_ archetypeID: String, name: String) throws -> Match {
        let match = Match(date: clock.value, result: .win)
        match.opponentArchetypeID = archetypeID
        match.opponentArchetypeName = name
        context.insert(match)
        try context.save()
        return match
    }

    private func fetchDeck(_ uuid: UUID) throws -> Deck {
        try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == uuid })).first)
    }
}
