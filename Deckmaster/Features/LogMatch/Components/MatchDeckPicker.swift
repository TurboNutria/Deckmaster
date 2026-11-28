import SwiftUI

/// The deck played, and its version when it has more than one.
struct MatchDeckPicker: View {
    /// Most recently played first.
    let decks: [Deck]
    let deckID: UUID?
    @Binding var versionNumber: Int?
    let onChooseDeck: (UUID?) -> Void

    var body: some View {
        Picker(.logMatchDeckLabel, selection: Binding(get: { deckID }, set: onChooseDeck)) {
            Text(.logMatchNoDeckOption).tag(UUID?.none)
            ForEach(decks) { deck in
                Text(deck.name).tag(Optional(deck.uuid))
            }
        }
        if let versions = decks.first(where: { $0.uuid == deckID })?.versions, versions.count > 1 {
            let current = versions.map(\.number).max()
            Picker(.logMatchVersionLabel, selection: $versionNumber) {
                ForEach(versions.map(\.number).sorted(by: >), id: \.self) { number in
                    if number == current {
                        Text(.logMatchCurrentVersionOption(number)).tag(Int?.none)
                    } else {
                        Text(.deckDetailVersionLabel(number)).tag(Optional(number))
                    }
                }
            }
        }
    }
}
