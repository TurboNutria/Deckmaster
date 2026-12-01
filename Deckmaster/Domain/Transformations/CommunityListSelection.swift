/// Which community lists are worth keeping: the best placed in each
/// tournament, then the best few of each archetype and format.
nonisolated enum CommunityListSelection {
    enum Constants {
        /// A top-16 finish in a weekly event of ~80 players is still a good list.
        static let topCut = 16
        static let listsPerArchetype = 10
        /// Fewer cards is a partial or broken submission.
        static let minimumCardCount = 60
    }

    /// Ordered by archetype, then placing, then the bigger event, then the newer one.
    static func pick(
        _ drafts: [CommunityDeckListDraft],
        topCut: Int = Constants.topCut,
        perArchetype: Int = Constants.listsPerArchetype
    ) -> [CommunityDeckListDraft] {
        let kept = drafts.filter { $0.placing <= topCut && $0.list.cardCount >= Constants.minimumCardCount }
        let grouped = Dictionary(grouping: kept) { GroupKey(archetypeID: $0.archetypeID, format: $0.format) }
        return grouped.keys.sorted().flatMap { key in
            grouped[key, default: []].sorted(by: isBetter).prefix(perArchetype)
        }
    }

    private struct GroupKey: Hashable, Comparable {
        let archetypeID: String
        let format: GameFormat

        static func < (lhs: GroupKey, rhs: GroupKey) -> Bool {
            (lhs.archetypeID, lhs.format.rawValue) < (rhs.archetypeID, rhs.format.rawValue)
        }
    }

    private static func isBetter(_ lhs: CommunityDeckListDraft, _ rhs: CommunityDeckListDraft) -> Bool {
        if lhs.placing != rhs.placing { return lhs.placing < rhs.placing }
        if lhs.playerCount != rhs.playerCount { return (lhs.playerCount ?? 0) > (rhs.playerCount ?? 0) }
        if lhs.tournamentDate != rhs.tournamentDate { return lhs.tournamentDate > rhs.tournamentDate }
        return lhs.tournamentID < rhs.tournamentID
    }
}
