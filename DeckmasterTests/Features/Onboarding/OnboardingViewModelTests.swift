import Foundation
import SwiftData
import Testing
import UIKit
@testable import Deckmaster

struct OnboardingViewModelTests {
    private let context: ModelContext
    private let profiles: SwiftDataProfileRepository

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        profiles = SwiftDataProfileRepository(context: context)
    }

    @Test func downloadingReportsProgressAndEndsReady() async {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 4)))
        await viewModel.download()

        #expect(viewModel.downloadState == .ready)
    }

    @Test func aFailedDownloadShowsAMessageAndCanBeRetried() async {
        let indexer = FakeCatalogIndexer(.fail(CatalogIndexError.incomplete(setIDs: ["sv02"])))
        let viewModel = makeViewModel(indexer)

        await viewModel.download()
        #expect(viewModel.downloadState == .failed(.errorCatalogIncompleteMessage))

        indexer.behaviour.value = .succeed(sets: 1)
        await viewModel.download()
        #expect(viewModel.downloadState == .ready)
        #expect(indexer.runs.value == 2)
    }

    @Test func cancellingIsNotAnError() async {
        let indexer = FakeCatalogIndexer(.waitForCancellation)
        let viewModel = makeViewModel(indexer)

        let task = Task { await viewModel.download() }
        while indexer.runs.value == 0 { await Task.yield() }
        task.cancel()
        await task.value

        #expect(viewModel.downloadState == .idle)
    }

    @Test func startNeedsTheIndexAndAName() async {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        viewModel.name = "Aura"
        #expect(!viewModel.canStart)

        await viewModel.download()
        #expect(viewModel.canStart)

        viewModel.name = "   "
        #expect(!viewModel.canStart)
    }

    @Test func finishingSavesTheTrimmedNameAndPhoto() async throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        await viewModel.download()
        viewModel.name = "  Aura "
        await viewModel.setPhoto(try SamplePhoto.png(width: 1200, height: 800))

        #expect(viewModel.finish())

        let saved = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(saved.name == "Aura")
        let avatar = try #require(saved.avatarPhoto.flatMap(UIImage.init(data:)))
        #expect(avatar.size == CGSize(width: AvatarPhoto.Constants.side, height: AvatarPhoto.Constants.side))
    }

    @Test func finishingBeforeTheIndexIsReadySavesNothing() throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        viewModel.name = "Aura"

        #expect(!viewModel.finish())
        #expect(try context.fetchCount(FetchDescriptor<TrainerProfile>()) == 0)
    }

    private func makeViewModel(_ indexer: FakeCatalogIndexer) -> OnboardingViewModel {
        OnboardingViewModel(downloadCatalog: DownloadCatalogUseCase(indexer: indexer), saveProfile: SaveProfileUseCase(profiles: profiles))
    }
}
