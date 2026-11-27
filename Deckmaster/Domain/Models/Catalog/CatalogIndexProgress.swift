nonisolated struct CatalogIndexProgress: Sendable, Equatable {
    var completedSets: Int
    var totalSets: Int

    var fraction: Double {
        totalSets == 0 ? 1 : Double(completedSets) / Double(totalSets)
    }
}
