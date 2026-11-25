nonisolated enum CatalogIndexError: Error, Equatable {
    /// These sets could not be downloaded. Everything else was saved, and
    /// indexing again only fetches what is missing.
    case incomplete(setIDs: [String])
}
