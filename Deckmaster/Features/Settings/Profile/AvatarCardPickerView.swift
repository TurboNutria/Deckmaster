import SwiftData
import SwiftUI

/// Any card in the collection can be the avatar, one entry per card whatever its variants.
struct AvatarCardPickerView: View {
    let selectedCardID: String?
    let onChoose: (String) -> Void

    @Query private var owned: [OwnedCard]
    @State private var searchText = ""

    var body: some View {
        let cardIDs = Array(Set(owned.filter { $0.quantity > 0 }.map(\.cardID)))
        Group {
            if cardIDs.isEmpty {
                ContentUnavailableView(
                    "No cards yet",
                    systemImage: "rectangle.portrait.on.rectangle.portrait.slash",
                    description: Text("Cards you add to your collection can be your avatar.")
                )
            } else {
                AvatarCardGridView(cardIDs: cardIDs, searchText: searchText, selectedCardID: selectedCardID, onChoose: onChoose)
            }
        }
        .navigationTitle("Choose a card")
        .searchable(text: $searchText, prompt: "Card name")
    }
}
