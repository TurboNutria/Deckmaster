import Foundation

/// What the archetype picker lists for a search, worked out from plain values.
nonisolated struct ArchetypePickerSections: Hashable, Sendable {
    nonisolated enum Constants {
        static let recentCount = 5
    }

    /// The last few opponents, newest first; hidden while searching.
    let recent: [ArchetypeChoice]
    let custom: [ArchetypeChoice]
    /// Most played first. Without a search, only those seen lately in the format.
    let limitless: [ArchetypeChoice]
    /// The trimmed search, offered as a new custom archetype when nothing has that name.
    let newName: String?

    /// `recentOpponents` are (id, copied name) of matches, newest first.
    init(
        query: String,
        custom: [ArchetypeChoice],
        cached: [ArchetypeChoice],
        recentOpponents: [(id: String, name: String)],
        showsRecent: Bool
    ) {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches: (ArchetypeChoice) -> Bool = { query.isEmpty || $0.name.localizedStandardContains(query) }

        self.custom = custom.filter(matches).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        self.limitless = cached
            .filter { query.isEmpty ? ($0.playerCount ?? 0) > 0 : matches($0) }
            .sorted { lhs, rhs in
                if lhs.playerCount != rhs.playerCount { return (lhs.playerCount ?? 0) > (rhs.playerCount ?? 0) }
                return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }

        if showsRecent, query.isEmpty {
            let known = Dictionary((custom + cached).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            let counts = Dictionary(recentOpponents.map { ($0.id, 1) }, uniquingKeysWith: +)
            var seen = Set<String>()
            self.recent = recentOpponents
                .filter { seen.insert($0.id).inserted }
                .prefix(Constants.recentCount)
                .map { opponent in
                    var choice = known[opponent.id] ?? ArchetypeChoice(id: opponent.id, name: opponent.name)
                    choice.matchCount = counts[opponent.id]
                    return choice
                }
        } else {
            self.recent = []
        }

        let taken = (custom + cached).contains { $0.name.compare(query, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }
        self.newName = query.isEmpty || taken ? nil : query
    }

    var isEmpty: Bool {
        recent.isEmpty && custom.isEmpty && limitless.isEmpty
    }
}
