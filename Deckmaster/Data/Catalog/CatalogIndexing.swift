nonisolated protocol CatalogIndexing: Sendable {
    func indexCatalog(onProgress: @Sendable (CatalogIndexProgress) async -> Void) async throws
}

extension CatalogIndexer: CatalogIndexing {}
