/// Which of a deck's matches its stats count.
nonisolated struct DeckStatsFilter: Hashable, Sendable {
    /// Nil counts every version.
    var versionNumber: Int?
    var includesCasual = true

    init(versionNumber: Int? = nil, includesCasual: Bool = true) {
        self.versionNumber = versionNumber
        self.includesCasual = includesCasual
    }
}
