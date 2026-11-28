import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct ResolveDeckListUseCaseTests {
    private let container: ModelContainer
    private let details = FakeCardDetailsLoader()
    private let useCase: ResolveDeckListUseCase

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        let set = CatalogSet(setID: "sv02", name: "Paldea Evolved")
        set.ptcglCode = "PAL"
        context.insert(set)
        context.insert(CatalogCard(cardID: "sv02-001", setID: "sv02", localID: "001", name: "Hoppip", sortIndex: 0))
        let iono = CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 1)
        iono.categoryRaw = CardCategory.trainer.rawValue
        context.insert(iono)
        try context.save()
        useCase = ResolveDeckListUseCase(resolver: CardResolver(modelContainer: container), cardDetails: details)
    }

    @Test func downloadsOnlyTheDetailsThatAreMissing() async throws {
        let resolved = try await useCase.execute(list("4 Hoppip PAL 1\n4 Iono PAL 185\n1 Not A Card\n"), format: .standard)

        #expect(details.requests.value == [["sv02-001"]])
        #expect(resolved.map(\.match) == [.exact, .exact, .notFound])
    }

    @Test func withEveryDetailNothingIsDownloaded() async throws {
        _ = try await useCase.execute(list("4 Iono PAL 185\n"), format: .standard)

        #expect(details.requests.value.isEmpty)
    }

    @Test func offlineTheLinesAreStillMatched() async throws {
        details.error.value = URLError(.notConnectedToInternet)

        let resolved = try await useCase.execute(list("4 Hoppip PAL 1\n"), format: .standard)

        #expect(resolved.first?.entry?.cardID == "sv02-001")
        #expect(resolved.first?.entry?.hasDetails == false)
    }

    @Test func cancellingStopsTheImport() async throws {
        details.error.value = CancellationError()

        await #expect(throws: CancellationError.self) {
            try await useCase.execute(list("4 Hoppip PAL 1\n"), format: .standard)
        }
    }

    private func list(_ text: String) -> DeckList {
        PTCGLCodec.decode(text).list
    }
}
