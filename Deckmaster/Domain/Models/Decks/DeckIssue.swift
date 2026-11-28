/// A rule the deck breaks. Shown as a warning; it never blocks saving or playing.
nonisolated enum DeckIssue: Hashable, Sendable {
    /// Not exactly 60 cards.
    case cardCount(Int)
    /// More than four copies of a name that isn't basic Energy.
    case tooManyCopies(name: String, count: Int)
    case tooManyAceSpecs(Int)
    case tooManyRadiants(Int)
    /// More than one copy of a Prism Star name.
    case tooManyPrismStarCopies(name: String, count: Int)
    case noBasicPokemon
    /// Copies that can't be played in the deck's format.
    case notLegal(copies: Int, format: GameFormat)
}
