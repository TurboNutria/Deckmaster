import Foundation

extension DeckList {
    /// For exporting to PTCGL: set code and number for every card the catalog knows.
    nonisolated init(exporting cards: [DeckCard], catalog: [CatalogCard], sets: [CatalogSet], now: Date) {
        let catalogByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let releaseDates = sets.reduce(into: [String: Date]()) { $0[$1.setID] = $1.releaseDate }
        let codes = sets.reduce(into: [String: String]()) { $0[$1.setID] = $1.ptcglCode }
        self.init(entries: cards.sorted { $0.position < $1.position }.map { card in
            let catalogCard = catalogByID[card.cardID]
            let entry = card.entry(catalogCard: catalogCard, setReleaseDate: catalogCard.flatMap { releaseDates[$0.setID] }, now: now)
            let reference = catalogCard.flatMap { catalogCard in
                codes[catalogCard.setID].map { PrintingReference(setCode: $0, number: catalogCard.localID) }
            }
            return DeckListEntry(count: entry.count, name: entry.name, reference: reference, section: entry.category ?? card.section)
        })
    }
}
