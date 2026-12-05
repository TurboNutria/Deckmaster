import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CardDetailsLoaderTests {
    let container: ModelContainer
    let client = FakeTCGdexClient()
    private let clock = LockedBox(Date(timeIntervalSince1970: 1_800_000_000))
    let loader: CardDetailsLoader

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        let clock = clock
        loader = CardDetailsLoader(modelContainer: container, client: client, now: { clock.value })

        let context = ModelContext(container)
        context.insert(CatalogCard(cardID: "sv02-001", setID: "sv02", localID: "001", name: "Hoppip", sortIndex: 0))
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 3))
        context.insert(CatalogCard(cardID: "sve-001", setID: "sve", localID: "001", name: "Grass Energy", sortIndex: 0))
        try context.save()
    }

    @Test func loadsPokemonDetailsAndItsKey() async throws {
        try await loader.loadDetails(for: ["sv02-001"])

        let hoppip = try #require(try card("sv02-001"))
        #expect(hoppip.category == .pokemon)
        #expect(hoppip.hp == 50)
        #expect(hoppip.attacks == [CardAttack(name: "Splashing Dodge", cost: ["Grass"], damage: "10", effect: hoppip.attacks.first?.effect)])
        #expect(hoppip.variants == [.normal, .reverse])
        #expect(hoppip.isStandardLegal == false)
        #expect(hoppip.detailsFetchedAt == clock.value)
        #expect(hoppip.functionalKey == FunctionalKey.pokemon(name: "Hoppip", abilities: [], attacks: ["Splashing Dodge"]).rawValue)
    }

    @Test func trainersAndEnergyGetANameKey() async throws {
        try await loader.loadDetails(for: ["sv02-185", "sve-001"])

        #expect(try card("sv02-185")?.functionalKey == "trainer:iono")
        #expect(try card("sv02-185")?.trainerType == "Supporter")
        #expect(try card("sve-001")?.functionalKey == "energy:grass energy")
        #expect(try card("sve-001")?.energyType == "Normal")
    }

    @Test func fillsInTheKeyOfCopiesAlreadyOwned() async throws {
        let context = ModelContext(container)
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 2))
        context.insert(OwnedCard(cardID: "sv02-185", variant: .reverse, quantity: 1))
        try context.save()

        try await loader.loadDetails(for: ["sv02-185"])

        let owned = try ModelContext(container).fetch(FetchDescriptor<OwnedCard>())
        #expect(owned.map(\.functionalKey) == ["trainer:iono", "trainer:iono"])
    }

    @Test func fillsInTheKeyAndCategoryOfDeckCards() async throws {
        let context = ModelContext(container)
        let row = DeckCard(cardID: "sv02-185", name: "Iono", count: 4, position: 0)
        row.section = .pokemon
        context.insert(row)
        try context.save()

        try await loader.loadDetails(for: ["sv02-185"])

        let stored = try #require(try ModelContext(container).fetch(FetchDescriptor<DeckCard>()).first)
        #expect(stored.functionalKey == "trainer:iono")
        #expect(stored.section == .trainer, "The catalog wins over the section the list gave")
    }

    @Test func deckCardsWithAKeyButNoSectionGetTheCategory() async throws {
        let context = ModelContext(container)
        let row = DeckCard(cardID: "sv02-185", name: "Iono", count: 4, position: 0)
        row.functionalKey = "trainer:iono"
        context.insert(row)
        try context.save()

        try await loader.loadDetails(for: ["sv02-185"])

        let stored = try #require(try ModelContext(container).fetch(FetchDescriptor<DeckCard>()).first)
        #expect(stored.section == .trainer)
    }

    @Test func oneFailingCardDoesNotStopTheOthers() async throws {
        client.failing.value = ["card-sv02-001"]

        await #expect(throws: NetworkError.self) {
            try await loader.loadDetails(for: ["sv02-001", "sv02-185", "sve-001"])
        }

        #expect(try card("sv02-001")?.category == nil)
        #expect(try card("sv02-185")?.category == .trainer)
        #expect(try card("sve-001")?.category == .energy)
    }

    @Test func freshDetailsAreNotDownloadedAgain() async throws {
        try await loader.loadDetails(for: ["sv02-185"])
        try await loader.loadDetails(for: ["sv02-185"])
        #expect(client.requests.value == ["card-sv02-185"])

        clock.value += CardDetailsLoader.Constants.maxDetailsAge + 1
        try await loader.loadDetails(for: ["sv02-185"])
        #expect(client.requests.value.count == 2)
    }

    @Test func cardsOutsideTheIndexAreIgnored() async throws {
        try await loader.loadDetails(for: ["nope-001"])

        #expect(client.requests.value.isEmpty)
    }

    private func card(_ cardID: String) throws -> CatalogCard? {
        try ModelContext(container).fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.cardID == cardID })).first
    }
}

extension CardDetailsLoaderTests {
    @Test func copiesAddedAfterTheDetailsStillGetTheKey() async throws {
        try await loader.loadDetails(for: ["sv02-185"])
        let context = ModelContext(container)
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 1))
        try context.save()

        try await loader.loadDetails(for: ["sv02-185"])

        #expect(client.requests.value == ["card-sv02-185"])
        #expect(try ModelContext(container).fetch(FetchDescriptor<OwnedCard>()).first?.functionalKey == "trainer:iono")
    }
}

extension CardDetailsLoaderTests {
    private enum Stress {
        static let rounds = 25
        static let overlappingCalls = 4
    }

    /// The detail screen loads its card while the printings row loads the same
    /// name's other cards, so calls overlap on the loader's one context.
    @Test func overlappingLoadsShareTheContextSafely() async throws {
        let ids = ["sv02-001", "sv02-185", "sve-001"]
        let loader = loader
        for _ in 0..<Stress.rounds {
            clock.value += CardDetailsLoader.Constants.maxDetailsAge + 1
            try await withThrowingTaskGroup { group in
                for _ in 0..<Stress.overlappingCalls {
                    group.addTask { try await loader.loadDetails(for: ids) }
                }
                try await group.waitForAll()
            }
        }

        let cards = try ModelContext(container).fetch(FetchDescriptor<CatalogCard>())
        #expect(cards.allSatisfy { $0.detailsFetchedAt == clock.value && $0.functionalKey != nil })
    }
}
