/// The parts of the Limitless API the app reads. Unknown fields are ignored,
/// including each player's decklist.
nonisolated struct LimitlessTournament: Decodable, Sendable {
    let id: String
    let name: String
    /// ISO 8601, kept as text: nothing sorts or shows it.
    let date: String
    let players: Int?
}

nonisolated struct LimitlessStanding: Decodable, Sendable {
    /// Missing when the game or tournament has no deck categorisation.
    let deck: LimitlessDeck?
}

nonisolated struct LimitlessDeck: Decodable, Sendable {
    /// "dragapult-ex"; "other" for decks Limitless couldn't place.
    let id: String
    let name: String
    /// Pokémon names ("dragapult"), not URLs.
    let icons: [String]?
}
