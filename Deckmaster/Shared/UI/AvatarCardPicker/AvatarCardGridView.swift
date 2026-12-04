import SwiftUI

/// Cards as the circles they'd make as avatar. Choosing one closes the picker.
struct AvatarCardGridView: View {
    private enum Constants {
        static let cellWidth: CGFloat = 96
        static let spacing: CGFloat = 12
    }

    let cards: [CatalogCard]
    let selectedCardID: String?
    let onChoose: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: Constants.cellWidth), spacing: Constants.spacing)], spacing: Constants.spacing) {
                ForEach(cards) { card in
                    Button {
                        onChoose(card.cardID)
                        dismiss()
                    } label: {
                        AvatarCardCell(card: card, isSelected: card.cardID == selectedCardID)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.immediately)
    }
}
