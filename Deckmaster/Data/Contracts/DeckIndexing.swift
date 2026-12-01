/// Keeps Spotlight's copy of the decks, and the deck names Siri's phrases
/// expand to, in step with the store.
protocol DeckIndexing {
    func reindex(_ decks: [DeckSnapshot]) async
}
