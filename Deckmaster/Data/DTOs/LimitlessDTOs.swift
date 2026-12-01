/// The parts of the Limitless API the app reads. Unknown fields are ignored.
nonisolated struct LimitlessTournament: Decodable, Sendable {
    let id: String
    let name: String
    /// ISO 8601 with milliseconds: "2026-12-01T03:00:00.000Z".
    let date: String
    let players: Int?
}

nonisolated struct LimitlessStanding: Decodable, Sendable {
    /// Missing when the game or tournament has no deck categorisation.
    let deck: LimitlessDeck?
    /// Nil while the tournament is still running.
    let placing: Int?
    let record: LimitlessRecord?
    /// Nil when the player didn't submit one, or it isn't in the shape the
    /// Pokémon TCG uses. A list the app can't read never fails the standings.
    let decklist: LimitlessDecklist?

    private enum CodingKeys: String, CodingKey {
        case deck, placing, record, decklist
    }

    init(deck: LimitlessDeck?, placing: Int? = nil, record: LimitlessRecord? = nil, decklist: LimitlessDecklist? = nil) {
        self.deck = deck
        self.placing = placing
        self.record = record
        self.decklist = decklist
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        deck = try container.decodeIfPresent(LimitlessDeck.self, forKey: .deck)
        placing = try? container.decodeIfPresent(Int.self, forKey: .placing)
        record = try? container.decodeIfPresent(LimitlessRecord.self, forKey: .record)
        decklist = try? container.decodeIfPresent(LimitlessDecklist.self, forKey: .decklist)
    }
}

nonisolated struct LimitlessDeck: Decodable, Sendable {
    /// "dragapult-ex"; "other" for decks Limitless couldn't place.
    let id: String
    let name: String
    /// Pokémon names ("dragapult"), not URLs.
    let icons: [String]?
}

nonisolated struct LimitlessRecord: Decodable, Sendable {
    let wins: Int
    let losses: Int
    let ties: Int
}

nonisolated struct LimitlessDecklist: Decodable, Sendable {
    let pokemon: [LimitlessDecklistCard]?
    let trainer: [LimitlessDecklistCard]?
    let energy: [LimitlessDecklistCard]?
}

/// "4 Dreepy TWM 128": the set is the PTCGL code.
nonisolated struct LimitlessDecklistCard: Decodable, Sendable {
    let count: Int
    let name: String
    let set: String?
    let number: String?
}
