import Foundation

/// A resolved community list laid out like the deck page: sections of cards,
/// greyed where the collection falls short.
struct CommunityListPreviewData {
    let sections: [DeckDetailViewData.Section]
    let validation: DeckValidation
    let cardCount: Int
    let missingCount: Int
    /// Lines the catalog didn't match; the review asks about them.
    let notFoundCount: Int

    init(lines: [ResolvedDeckLine], owned: [OwnedCopies], format: GameFormat) {
        let found = lines.filter { $0.entry != nil }
        let entries = found.compactMap(\.entry)
        let missing = MissingCards(deck: entries, owned: owned)
        let validation = DeckValidator.validate(entries, format: format)

        var cellsByCategory: [CardCategory?: [DeckDetailViewData.Cell]] = [:]
        var seen: Set<String> = []
        for line in found {
            guard let entry = line.entry, seen.insert(entry.cardID).inserted else { continue }
            // A printing listed twice shows once, with both counts.
            let count = entries.filter { $0.cardID == entry.cardID }.reduce(0) { $0 + $1.count }
            let cell = DeckDetailViewData.Cell(
                id: entry.cardID,
                name: entry.name,
                count: count,
                owned: missing[entry.cardID]?.owned ?? .zero,
                imageBaseURL: line.imageBaseURL,
                isNotLegal: validation.notLegalCardIDs.contains(entry.cardID)
            )
            cellsByCategory[entry.category ?? line.line.section, default: []].append(cell)
        }
        let order: [CardCategory?] = CardCategory.allCases + [nil]
        sections = order.compactMap { category in
            cellsByCategory[category].map { DeckDetailViewData.Section(category: category, cells: $0) }
        }
        self.validation = validation
        cardCount = entries.reduce(0) { $0 + $1.count }
        missingCount = missing.missingCount
        notFoundCount = lines.count - found.count
    }
}
