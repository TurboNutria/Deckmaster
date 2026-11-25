import DeckmasterDomain
import SwiftData
import SwiftUI

/// The recognised card: what it is, how many are owned, and the variant to add.
struct ScanMatchView: View {
    @Binding var selectedVariant: CardVariant
    let onAdd: () -> Void

    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]

    @ScaledMetric(relativeTo: .body) private var thumbnailWidth: CGFloat = 56

    init(cardID: String, selectedVariant: Binding<CardVariant>, onAdd: @escaping () -> Void) {
        _selectedVariant = selectedVariant
        self.onAdd = onAdd
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
        _owned = Query(filter: #Predicate<OwnedCard> { $0.cardID == cardID })
    }

    var body: some View {
        if let card = cards.first {
            let set = sets.first { $0.setID == card.setID }
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    CardImageView(imageBaseURL: card.imageBaseURL)
                        .frame(width: thumbnailWidth)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(card.name)
                            .font(.headline)
                        Text(subtitle(card: card, set: set))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                HStack(spacing: 12) {
                    Picker("Variant", selection: $selectedVariant) {
                        ForEach(CardVariant.displayed(available: card.variants, owned: []), id: \.self) { variant in
                            Text(variant.displayName).tag(variant)
                        }
                    }
                    .pickerStyle(.segmented)
                    Button("Add", action: onAdd)
                        .buttonStyle(.borderedProminent)
                }
            }
        }
    }

    private func subtitle(card: CatalogCard, set: CatalogSet?) -> String {
        let code = set?.ptcglCode.map { "\($0) \(card.localID)" } ?? card.localID
        let total = owned.reduce(0) { $0 + $1.quantity }
        let ownedText = String(localized: "you own \(total)")
        return [set?.name, code, ownedText].compactMap(\.self).joined(separator: " · ")
    }
}
