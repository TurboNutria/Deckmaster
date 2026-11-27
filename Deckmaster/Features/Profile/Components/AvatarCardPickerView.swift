import SwiftData
import SwiftUI

/// Any card in the collection can be the avatar, one entry per card whatever its variants.
struct AvatarCardPickerView: View {
    private enum Constants {
        static let emptySymbol = "rectangle.portrait.on.rectangle.portrait.slash"
    }

    let selectedCardID: String?
    let onChoose: (String) -> Void

    @Query private var owned: [OwnedCard]
    @State private var searchText = ""

    var body: some View {
        let cardIDs = Array(Set(owned.filter { $0.quantity > 0 }.map(\.cardID)))
        Group {
            if cardIDs.isEmpty {
                ContentUnavailableView(
                    .profileNoCardsTitle,
                    systemImage: Constants.emptySymbol,
                    description: Text(.profileNoCardsDescription)
                )
            } else {
                AvatarCardGridView(cardIDs: cardIDs, searchText: searchText, selectedCardID: selectedCardID, onChoose: onChoose)
            }
        }
        .containerBackground(.themeBackground, for: .navigation)
        .navigationTitle(.profileChooseCardTitle)
        .searchable(text: $searchText, prompt: Text(.profileCardSearchPrompt))
    }
}
