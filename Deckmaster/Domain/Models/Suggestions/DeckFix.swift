/// What applying a suggestion does: add copies of a card, found the way an
/// imported line is, and cut others so a full deck stays at 60. With a
/// reference, that printing; without one, the newest printing of the name
/// legal in the deck's format.
nonisolated struct DeckFix: Hashable, Sendable {
    /// Copies of a card to take out, whatever their printing.
    struct Cut: Hashable, Sendable {
        let name: String
        let count: Int
    }

    let line: DeckListEntry
    var cuts: [Cut] = []

    var copies: Int {
        line.count
    }
}
