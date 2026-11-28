nonisolated protocol CardResolving: Sendable {
    /// One result per line, in the same order. The format breaks ties when
    /// a line only gives a name.
    func resolve(_ lines: [DeckListEntry], format: GameFormat) async throws -> [ResolvedDeckLine]
}

extension CardResolver: CardResolving {}
