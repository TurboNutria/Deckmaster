import Foundation
import SwiftData
import Testing
import DeckmasterDomain
@testable import Deckmaster

struct SwiftDataCollectionRepositoryTests {
    private let container: ModelContainer
    private let context: ModelContext
    let repository: SwiftDataCollectionRepository

    let iono = CollectibleCard(cardID: "sv02-185", setID: "sv02", name: "Iono", functionalKey: .trainer(name: "Iono"))

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        context = ModelContext(container)
        repository = SwiftDataCollectionRepository(context: context)
    }

    @Test func addingCreatesARowWithTheCopiedData() throws {
        try repository.add(1, of: iono, variant: .normal)

        let rows = try owned()
        #expect(rows.count == 1)
        #expect(rows.first?.quantity == 1)
        #expect(rows.first?.name == "Iono")
        #expect(rows.first?.setID == "sv02")
        #expect(rows.first?.functionalKey == "trainer:iono")
    }

    @Test func addingAgainSumsIntoTheSameRow() throws {
        try repository.add(1, of: iono, variant: .normal)
        try repository.add(2, of: iono, variant: .normal)

        #expect(try owned().map(\.quantity) == [3])
    }

    @Test func variantsAreCountedSeparately() throws {
        try repository.add(1, of: iono, variant: .normal)
        try repository.add(1, of: iono, variant: .reverse)

        #expect(try owned().count == 2)
    }

    @Test func settingZeroRemovesTheCard() throws {
        try repository.add(2, of: iono, variant: .normal)
        try repository.setQuantity(0, of: iono, variant: .normal)

        #expect(try owned().isEmpty)
    }

    @Test func aLaterAddFillsInTheMissingFunctionalKey() throws {
        var withoutDetails = iono
        withoutDetails.functionalKey = nil
        try repository.add(1, of: withoutDetails, variant: .normal)
        #expect(try owned().first?.functionalKey == nil)

        try repository.add(1, of: iono, variant: .normal)
        #expect(try owned().first?.functionalKey == "trainer:iono")
    }

    @Test func addingFoldsDuplicatesIntoTheOldestRow() throws {
        let older = insertDuplicate(quantity: 1, addedAt: .distantPast)
        insertDuplicate(quantity: 2, addedAt: .now)

        try repository.add(1, of: iono, variant: .normal)

        let rows = try owned()
        #expect(rows.count == 1)
        #expect(rows.first?.quantity == 4)
        #expect(rows.first?.persistentModelID == older.persistentModelID)
    }

    @Test func mergingDuplicatesKeepsDifferentVariantsApart() throws {
        insertDuplicate(quantity: 1, addedAt: .distantPast)
        insertDuplicate(quantity: 1, addedAt: .now, featured: true)
        insertDuplicate(quantity: 5, addedAt: .now, variant: .reverse)

        try repository.mergeDuplicates()

        let rows = try owned().sorted { $0.variantRaw < $1.variantRaw }
        #expect(rows.map(\.variant) == [.normal, .reverse])
        #expect(rows.map(\.quantity) == [2, 5])
        #expect(rows.first?.isFeatured == true)
    }

    @discardableResult
    private func insertDuplicate(quantity: Int, addedAt: Date, variant: CardVariant = .normal, featured: Bool = false) -> OwnedCard {
        let row = OwnedCard(cardID: iono.cardID, variant: variant, quantity: quantity)
        row.addedAt = addedAt
        row.isFeatured = featured
        context.insert(row)
        try? context.save()
        return row
    }

    func owned() throws -> [OwnedCard] {
        try context.fetch(FetchDescriptor<OwnedCard>())
    }
}

extension SwiftDataCollectionRepositoryTests {
    @Test func featuringMarksEveryVariantOfTheCard() throws {
        try repository.add(1, of: iono, variant: .normal)
        try repository.add(1, of: iono, variant: .reverse)

        try repository.setFeatured(true, cardID: iono.cardID)
        #expect(try owned().allSatisfy { $0.isFeatured })

        try repository.setFeatured(false, cardID: iono.cardID)
        #expect(try owned().allSatisfy { !$0.isFeatured })
    }
}
