nonisolated protocol CatalogIndexing: Sendable {
    func indexCatalog(onProgress: @escaping @Sendable (CatalogIndexProgress) async -> Void) async throws
}

extension CatalogIndexer: CatalogIndexing {}
