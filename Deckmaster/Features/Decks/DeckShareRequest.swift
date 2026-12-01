/// A sheet the Decks grid opens for one deck.
struct DeckShareRequest: Identifiable {
    let deck: Deck
    let kind: DeckShareKind

    var id: String {
        "\(deck.uuid)-\(kind.rawValue)"
    }
}
