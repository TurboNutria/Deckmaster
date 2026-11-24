import SwiftData
import SwiftUI

/// Everything screens need from outside themselves. Whoever opens a screen
/// builds its view model from here; previews and tests use `inMemory`.
final class AppDependencies {
    let modelContainer: ModelContainer
    let collection: any CollectionRepository
    let profiles: any ProfileRepository
    let catalogIndexer: any CatalogIndexing
    let cardDetails: any CardDetailsLoading
    let matcher: any CardMatching
    let images: ImageCache

    init(modelContainer: ModelContainer, client: any TCGdexFetching = TCGdexClient(), images: ImageCache = ImageCache()) {
        self.modelContainer = modelContainer
        self.collection = SwiftDataCollectionRepository(context: modelContainer.mainContext)
        self.profiles = SwiftDataProfileRepository(context: modelContainer.mainContext)
        self.catalogIndexer = CatalogIndexer(modelContainer: modelContainer, client: client)
        self.cardDetails = CardDetailsLoader(modelContainer: modelContainer, client: client)
        self.matcher = CardMatcher(modelContainer: modelContainer)
        self.images = images
    }

    static func live() throws -> AppDependencies {
        AppDependencies(modelContainer: try StoreFactory.makeContainer())
    }

    // Created once, so the environment default is stable.
    static let inMemory: AppDependencies = {
        do {
            return AppDependencies(modelContainer: try StoreFactory.makeContainer(at: .inMemory))
        } catch {
            fatalError("In-memory stores cannot fail to open: \(error)")
        }
    }()
}

extension EnvironmentValues {
    @Entry var dependencies: AppDependencies = .inMemory
}
