import Foundation

/// One archetype's cached lists in a format, with what its row shows.
struct CommunityArchetypeGroup: Identifiable {
    let id: String
    let name: String
    /// Players on it in the last standings read; sorts the screen.
    let playerCount: Int
    /// Best placed first.
    let lists: [CachedDeckList]

    var bestPlacing: Int? {
        lists.first?.placing
    }

    /// Most played first, then by name. Lists whose archetype isn't cached
    /// (it never should happen) show under their id.
    static func groups(lists: [CachedDeckList], archetypes: [CachedArchetype], format: GameFormat) -> [CommunityArchetypeGroup] {
        let archetypesByID = Dictionary(archetypes.map { ($0.archetypeID, $0) }, uniquingKeysWith: { first, _ in first })
        let inFormat = lists.filter { $0.format == format }
        return Dictionary(grouping: inFormat, by: \.archetypeID)
            .map { id, lists in
                let archetype = archetypesByID[id]
                return CommunityArchetypeGroup(
                    id: id,
                    name: archetype?.name ?? id,
                    playerCount: archetype?.playerCount(in: format) ?? .zero,
                    lists: lists.sorted(by: isBetter)
                )
            }
            .sorted { lhs, rhs in
                if lhs.playerCount != rhs.playerCount { return lhs.playerCount > rhs.playerCount }
                return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }
    }

    private static func isBetter(_ lhs: CachedDeckList, _ rhs: CachedDeckList) -> Bool {
        if lhs.placing != rhs.placing { return lhs.placing < rhs.placing }
        if lhs.playerCount != rhs.playerCount { return (lhs.playerCount ?? 0) > (rhs.playerCount ?? 0) }
        return lhs.tournamentDate > rhs.tournamentDate
    }
}
