/// What came out of a pasted decklist, including what could not be read,
/// so the import review can show it.
nonisolated struct DecodedDeckList: Hashable, Sendable {
    /// A line that is neither a card, a header nor decoration.
    nonisolated struct UnreadableLine: Hashable, Sendable {
        /// Counted from 1, as an editor shows it.
        let lineNumber: Int
        let text: String
    }

    let list: DeckList
    let unreadableLines: [UnreadableLine]
    /// The "Total Cards: 60" the list claims, to warn when lines went missing.
    let declaredTotal: Int?
}
