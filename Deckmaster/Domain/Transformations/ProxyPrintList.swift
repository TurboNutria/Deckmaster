/// Which copies to print: by default only those the collection doesn't
/// cover, else the whole deck. In deck order, one entry per copy.
nonisolated enum ProxyPrintList {
    static func copies(of cards: [ProxyCard], onlyMissing: Bool) -> [ProxyCopy] {
        cards.flatMap { card in
            let copies = onlyMissing ? max(card.count - card.owned, .zero) : card.count
            return Array(repeating: ProxyCopy(cardID: card.cardID, name: card.name, imageBaseURL: card.imageBaseURL), count: copies)
        }
    }
}
