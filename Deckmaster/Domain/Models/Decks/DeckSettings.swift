/// What the deck settings sheet edits. The list itself is saved apart.
nonisolated struct DeckSettings: Hashable, Sendable {
    var name: String
    var format: GameFormat
    var archetypeID: String?
    var heroCardID: String?
    var backgroundCardID: String?
}
