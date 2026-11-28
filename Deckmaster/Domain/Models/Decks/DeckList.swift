/// A deck as plain lines, before they are matched to the catalog or after
/// a deck is turned back into text for exporting.
nonisolated struct DeckList: Hashable, Sendable {
    var entries: [DeckListEntry]

    init(entries: [DeckListEntry] = []) {
        self.entries = entries
    }

    var cardCount: Int {
        entries.reduce(0) { $0 + $1.count }
    }

    func entries(in section: CardCategory?) -> [DeckListEntry] {
        entries.filter { $0.section == section }
    }
}
