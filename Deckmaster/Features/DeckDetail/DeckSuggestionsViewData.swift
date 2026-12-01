import Foundation

/// The Suggested section: what `DeckSuggestionEngine` finds in the deck,
/// and why there may be no staples.
struct DeckSuggestionsViewData {
    enum Note: Equatable {
        /// Staples need a Limitless archetype; a custom one has no lists.
        case noArchetype
        /// The archetype has too few recent lists to tell.
        case fewLists
    }

    let suggestions: [DeckSuggestion]
    let note: Note?

    init(entries: [DeckEntry], catalog: [CatalogCard], communityLists: [CachedDeckList], hasLimitlessArchetype: Bool) {
        let catalogByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let cards = entries.map { entry in
            let card = catalogByID[entry.cardID]
            return SuggestionCard(
                name: entry.name,
                count: entry.count,
                category: entry.category,
                traits: entry.traits,
                stage: card?.stage,
                evolvesFrom: card?.evolvesFrom
            )
        }
        let lists = communityLists.map { PTCGLCodec.decode($0.listText).list }
        suggestions = DeckSuggestionEngine.suggestions(for: cards, communityLists: lists)
        note = if !hasLimitlessArchetype {
            .noArchetype
        } else if lists.count < DeckSuggestionEngine.Constants.minimumLists {
            .fewLists
        } else {
            nil
        }
    }
}
