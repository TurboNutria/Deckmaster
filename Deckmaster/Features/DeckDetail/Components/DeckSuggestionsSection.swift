import SwiftUI

/// Suggested: fixes for the deck, from our rules and from community lists of
/// its archetype. Applying one adds its copies, through the versioning policy.
struct DeckSuggestionsSection: View {
    let data: DeckSuggestionsViewData
    let titleStyle: Color
    let applyingIDs: Set<String>
    let onApply: (DeckSuggestion) -> Void

    var body: some View {
        GlassSection(title: Text(.deckSuggestionsHeader), titleStyle: titleStyle) {
            if data.suggestions.isEmpty {
                Text(.deckSuggestionsNoneLabel)
                    .foregroundStyle(.secondary)
            }
            ForEach(data.suggestions) { suggestion in
                DeckSuggestionRow(suggestion: suggestion, isApplying: applyingIDs.contains(suggestion.id)) {
                    onApply(suggestion)
                }
            }
        } footer: {
            switch data.note {
            case .noArchetype?: Text(.deckSuggestionsNoArchetypeFooter)
            case .fewLists?: Text(.deckSuggestionsFewListsFooter)
            case nil: EmptyView()
            }
        }
    }
}
