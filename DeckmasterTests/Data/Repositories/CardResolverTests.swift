import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CardResolverTests {
    private let container: ModelContainer
    private let resolver: CardResolver

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        Self.insertSet("sv02", code: "PAL", year: 2023, into: context)
        Self.insertSet("sve", code: "SVE", year: 2023, into: context)
        Self.insertSet("sv04.5", code: "PAF", year: 2024, into: context)
        Self.insertSet("sv06", code: "TWM", year: 2024, into: context)
        Self.insertSet("mee", code: "MEE", year: 2025, into: context)
        Self.insertSet("30th", code: "30C", year: 2026, into: context)
        Self.insertSet("30th-c", code: "30C", year: 2026, into: context)
        Self.insertSet("swshp", code: "SP", year: 2019, standard: false, into: context)
        Self.insertSet("smp", code: "SMP", year: 2017, standard: false, into: context)
        Self.insertSet("jumbo", code: nil, year: 2026, standard: false, into: context)
        for (id, name) in [
            ("sv02-001", "Hoppip"), ("sv02-172", "Boss's Orders"), ("sv02-185", "Iono"),
            ("sve-002", "Fire Energy"), ("mee-002", "Fire Energy"),
            ("sv04.5-080", "Iono"), ("jumbo-001", "Iono"),
            ("sv06-128", "Dreepy"),
            ("30th-015", "Pikachu"), ("30th-102", "Jirachi ex"), ("30th-c-015", "Charizard"),
            ("swshp-SWSH204", "Pikachu V"), ("smp-SM217", "Marshadow"),
        ] {
            let setID = String(id[..<id.lastIndex(of: "-")!])
            let localID = String(id[id.index(after: id.lastIndex(of: "-")!)...])
            context.insert(CatalogCard(cardID: id, setID: setID, localID: localID, name: name, sortIndex: 0))
        }
        try context.save()
        resolver = CardResolver(modelContainer: container, now: { Date(timeIntervalSince1970: 1_800_000_000) })
    }

    @Test(arguments: [
        ("4 Dreepy TWM 128", "sv06-128"),
        ("8 Basic {R} Energy SVE 02", "sve-002"),
        ("1 Jirachi ex 30C 102", "30th-102"),
        ("1 Pikachu 30C 15", "30th-015"),
        ("1 Charizard 30C 15", "30th-c-015"),
        ("1 Charizard 30C CC15", "30th-c-015"),
        ("1 Marshadow SMP 217", "smp-SM217"),
        ("1 Pikachu V SP SWSH204", "swshp-SWSH204"),
        ("1 Pikachu V PR-SW 204", "swshp-SWSH204"),
    ])
    func theReferencePicksThePrinting(line: String, cardID: String) async throws {
        let resolved = try await resolve(line)
        #expect(resolved.entry?.cardID == cardID)
        #expect(resolved.match == .exact)
    }

    @Test func aNameOnlyLineGetsTheNewestLegalPrinting() async throws {
        let resolved = try await resolve("4 Iono")
        #expect(resolved.entry?.cardID == "sv04.5-080", "Newer than PAL, and the jumbo card isn't legal")
        #expect(resolved.match == .byName)
    }

    @Test func theOldEnergyCodeIsReadAsANameOnly() async throws {
        let resolved = try await resolve("8 Basic {R} Energy Energy 2")
        #expect(resolved.entry?.cardID == "mee-002")
        #expect(resolved.match == .byName)
    }

    @Test(arguments: ["4 Iono PAL 999", "4 Iono PAL 1"])
    func aReferenceToAnotherCardFallsBackToTheNameInTheSameSet(line: String) async throws {
        let resolved = try await resolve(line)
        #expect(resolved.entry?.cardID == "sv02-185")
        #expect(resolved.match == .byName)
    }

    @Test func aNameTheNormalizerDoesNotKnowStillMatchesByReference() async throws {
        let resolved = try await resolve("2 Boss’s Orders (Ghetsis) PAL 172")
        #expect(resolved.entry?.cardID == "sv02-172")
        #expect(resolved.match == .exact)
    }

    @Test(arguments: ["1 Not A Card", "1 Not A Card XYZ 12"])
    func unknownCardsAreNotFound(line: String) async throws {
        let resolved = try await resolve(line)
        #expect(resolved.match == .notFound)
        #expect(resolved.entry == nil)
    }

    @Test func entriesCarryTheCatalogNameAndDetails() async throws {
        let context = ModelContext(container)
        let iono = try #require(try context.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.cardID == "sv02-185" })).first)
        iono.categoryRaw = CardCategory.trainer.rawValue
        iono.functionalKey = FunctionalKey.trainer(name: "Iono").rawValue
        iono.isStandardLegal = true
        iono.regulationMark = "G"
        try context.save()

        let resolved = try await resolve("3 Iono PAL 185")
        let entry = try #require(resolved.entry)
        #expect(entry.name == "Iono")
        #expect(entry.count == 3)
        #expect(entry.category == .trainer)
        #expect(entry.functionalKey == .trainer(name: "Iono"))
        #expect(entry.standardLegality == .legal)
        #expect(resolved.printing == PrintingReference(setCode: "PAL", number: "185"))

        let energy = try #require(try await resolve("4 Basic {R} Energy SVE 2").entry)
        #expect(energy.name == "Fire Energy")
        #expect(!energy.hasDetails)
        #expect(energy.traits == .basicEnergy)
    }

    @Test func everyLineGetsAResultInOrder() async throws {
        let decoded = PTCGLCodec.decode("4 Dreepy TWM 128\n1 Not A Card\n4 Iono PAL 185\n")
        let resolved = try await resolver.resolve(decoded.list.entries, format: .standard)
        #expect(resolved.map(\.match) == [.exact, .notFound, .exact])
        #expect(resolved.map(\.line) == decoded.list.entries)
    }

    @Test func aRotatedTrainerWithALegalReprintIsLegal() async throws {
        let context = ModelContext(container)
        Self.insertSet("sm1", code: "SUM", year: 2017, standard: false, into: context)
        Self.insertSet("sv01", code: "SVI", year: 2023, into: context)
        let text = "Search your deck for a Pokémon, reveal it, and put it into your hand."
        for (id, setID, number, isLegal) in [("sm1-135", "sm1", "135", false), ("sv01-196", "sv01", "196", true)] {
            let card = CatalogCard(cardID: id, setID: setID, localID: number, name: "Ultra Ball", sortIndex: 0)
            card.categoryRaw = CardCategory.trainer.rawValue
            card.effect = text
            card.isStandardLegal = isLegal
            card.isExpandedLegal = true
            card.detailsFetchedAt = .now
            context.insert(card)
        }
        try context.save()

        let resolved = try await resolve("4 Ultra Ball SUM 135")

        #expect(resolved.entry?.cardID == "sm1-135")
        #expect(resolved.entry?.standardLegality == .legal)
        #expect(resolved.reprintsNeedingDetails.isEmpty)
    }

    private func resolve(_ line: String, format: GameFormat = .standard) async throws -> ResolvedDeckLine {
        let entries = PTCGLCodec.decode(line).list.entries
        try #require(entries.count == 1, "The codec should read \(line)")
        return try #require(try await resolver.resolve(entries, format: format).first)
    }

    private static func insertSet(_ id: String, code: String?, year: Int, standard: Bool = true, into context: ModelContext) {
        let set = CatalogSet(setID: id, name: id)
        set.ptcglCode = code
        set.isStandardLegal = standard
        set.isExpandedLegal = true
        set.releaseDate = DateComponents(calendar: .init(identifier: .gregorian), year: year, month: 1, day: 1).date
        context.insert(set)
    }
}
