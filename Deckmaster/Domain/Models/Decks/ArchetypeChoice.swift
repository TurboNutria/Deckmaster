/// An archetype as a picker offers it: a custom one or a cached Limitless one.
nonisolated struct ArchetypeChoice: Hashable, Sendable, Identifiable {
    let id: String
    let name: String
    /// A card whose art stands for it; only custom archetypes have one.
    var iconCardID: String?
    /// Players in recent standings, in the format asked for; nil for custom ones.
    var playerCount: Int?
    /// Matches logged against it; set for recent opponents.
    var matchCount: Int?
}
