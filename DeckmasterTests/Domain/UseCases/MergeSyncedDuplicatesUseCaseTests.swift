import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct MergeSyncedDuplicatesUseCaseTests {
    private let context: ModelContext

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    @Test func aSyncedChangeFoldsDuplicatesIntoOneRow() async throws {
        insertRow(quantity: 2, addedAt: .distantPast)
        insertRow(quantity: 1, addedAt: .now)

        await makeUseCase(changes: FakeSyncedChanges()).watch()

        let rows = try context.fetch(FetchDescriptor<OwnedCard>())
        #expect(rows.map(\.quantity) == [3])
    }

    @Test func aSyncedChangeKeepsOnlyTheOldestProfile() async throws {
        let oldest = TrainerProfile(name: "From the phone")
        oldest.createdAt = .distantPast
        context.insert(oldest)
        context.insert(TrainerProfile(name: "From the Mac"))
        try context.save()

        await makeUseCase(changes: FakeSyncedChanges()).watch()

        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.name) == ["From the phone"])
    }

    @Test func nothingChangesWithoutDuplicates() async throws {
        insertRow(quantity: 2, addedAt: .now)

        await makeUseCase(changes: FakeSyncedChanges(count: 3)).watch()

        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity) == [2])
    }

    private func makeUseCase(changes: FakeSyncedChanges) -> MergeSyncedDuplicatesUseCase {
        MergeSyncedDuplicatesUseCase(
            collection: SwiftDataCollectionRepository(context: context),
            profiles: SwiftDataProfileRepository(context: context),
            syncedChanges: changes,
            settleDelay: .zero
        )
    }

    private func insertRow(quantity: Int, addedAt: Date) {
        let row = OwnedCard(cardID: "sv02-185", variant: .normal, quantity: quantity)
        row.addedAt = addedAt
        context.insert(row)
        try? context.save()
    }
}
