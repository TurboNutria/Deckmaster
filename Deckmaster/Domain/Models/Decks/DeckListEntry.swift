/// One line of a decklist: "4 Dreepy TWM 128".
nonisolated struct DeckListEntry: Hashable, Sendable {
    let count: Int
    /// As written, for showing and for matching by name when the reference fails.
    let name: String
    /// Nil when the line only gives a name ("4 Iono").
    let reference: PrintingReference?
    /// The section the line was listed under, if the list had headers.
    /// Pasted lists can put a card in the wrong one; the catalog's category wins.
    let section: CardCategory?
}
