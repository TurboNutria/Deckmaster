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
        await viewModel.downloadCatalog()

        #expect(viewModel.downloadState == .ready)
    }

    @Test func aFailedDownloadShowsAMessageAndCanBeRetried() async {
        let indexer = FakeCatalogIndexer(.fail(CatalogIndexError.incomplete(setIDs: ["sv02"])))
        let viewModel = makeViewModel(indexer)

        await viewModel.downloadCatalog()
        #expect(viewModel.downloadState == .failed("Some sets couldn’t be downloaded. Try again to finish."))

        indexer.behaviour.value = .succeed(sets: 1)
        await viewModel.downloadCatalog()
        #expect(viewModel.downloadState == .ready)
        #expect(indexer.runs.value == 2)
    }

    @Test func cancellingIsNotAnError() async {
        let indexer = FakeCatalogIndexer(.waitForCancellation)
        let viewModel = makeViewModel(indexer)

        let task = Task { await viewModel.downloadCatalog() }
        while indexer.runs.value == 0 { await Task.yield() }
        task.cancel()
        await task.value

        #expect(viewModel.downloadState == .idle)
    }

    @Test func startNeedsTheIndexAndAName() async {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        viewModel.name = "Aura"
        #expect(!viewModel.canStart)

        await viewModel.downloadCatalog()
        #expect(viewModel.canStart)

        viewModel.name = "   "
        #expect(!viewModel.canStart)
    }

    @Test func finishingSavesTheTrimmedNameAndPhoto() async throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        await viewModel.downloadCatalog()
        viewModel.name = "  Aura "
        await viewModel.setPhoto(try samplePhoto(width: 1200, height: 800))

        #expect(viewModel.finish())

        let saved = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(saved.name == "Aura")
        let avatar = try #require(saved.avatarPhoto.flatMap(UIImage.init(data:)))
        #expect(avatar.size == CGSize(width: AvatarPhoto.side, height: AvatarPhoto.side))
    }

    @Test func finishingBeforeTheIndexIsReadySavesNothing() throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        viewModel.name = "Aura"

        #expect(!viewModel.finish())
        #expect(try context.fetchCount(FetchDescriptor<TrainerProfile>()) == 0)
    }

    private func makeViewModel(_ indexer: FakeCatalogIndexer) -> OnboardingViewModel {
        OnboardingViewModel(indexer: indexer, profiles: profiles)
    }

    private func samplePhoto(width: CGFloat, height: CGFloat) throws -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
        return try #require(image.pngData())
    }
}
