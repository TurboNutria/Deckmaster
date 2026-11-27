/// Downloads the card index, reporting progress as sets arrive.
struct DownloadCatalogUseCase {
    private let indexer: any CatalogIndexing

    init(indexer: any CatalogIndexing) {
        self.indexer = indexer
    }

    func execute(onProgress: @escaping @Sendable (CatalogIndexProgress) async -> Void) async throws {
        try await indexer.indexCatalog(onProgress: onProgress)
    }
}
