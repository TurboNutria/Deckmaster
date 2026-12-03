// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftData
import SwiftUI

/// The recognised card: what it is, how many are owned, and the variant to add.
struct ScanMatchView: View {
    private enum Constants {
        static let thumbnailWidth: CGFloat = 56
        static let spacing: CGFloat = 12
        static let titleSpacing: CGFloat = 2
    }

    @Binding var selectedVariant: CardVariant
    let onAdd: () -> Void

    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]

    @ScaledMetric(relativeTo: .body) private var thumbnailWidth = Constants.thumbnailWidth

    init(cardID: String, selectedVariant: Binding<CardVariant>, onAdd: @escaping () -> Void) {
        _selectedVariant = selectedVariant
        self.onAdd = onAdd
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
        _owned = Query(filter: #Predicate<OwnedCard> { $0.cardID == cardID })
    }

    var body: some View {
        if let card = cards.first {
            let set = sets.first { $0.setID == card.setID }
            VStack(alignment: .leading, spacing: Constants.spacing) {
                HStack(spacing: Constants.spacing) {
                    CardImageView(imageBaseURL: card.imageBaseURL, cardName: card.name)
                        .frame(width: thumbnailWidth)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Constants.titleSpacing) {
                        Text(card.name)
                            .font(.headline)
                        Text(subtitle(card: card, set: set))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                HStack(spacing: Constants.spacing) {
                    Picker(.scannerVariantPicker, selection: $selectedVariant) {
                        ForEach(CardVariant.displayed(available: card.variants, owned: []), id: \.self) { variant in
                            Text(variant.displayName).tag(variant)
                        }
                    }
                    .pickerStyle(.segmented)
                    Button(.scannerAddButton, action: onAdd)
                        .themedProminentButtonStyle()
                }
            }
        }
    }

    private func subtitle(card: CatalogCard, set: CatalogSet?) -> String {
        let code = set?.ptcglCode.map { "\($0) \(card.localID)" } ?? card.localID
        let total = owned.reduce(.zero) { $0 + $1.quantity }
        let ownedText = String(localized: .scannerOwnedCountLabel(total))
        return [set?.name, code, ownedText].compactMap(\.self).joined(separator: TextSeparator.middleDot)
    }
}
#endif
