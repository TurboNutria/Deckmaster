import SwiftData
import SwiftUI

struct CardDetailContentView: View {
    let card: CatalogCard
    let viewModel: CardDetailViewModel

    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]
    @Query private var sameName: [CatalogCard]

    init(card: CatalogCard, viewModel: CardDetailViewModel) {
        self.card = card
        self.viewModel = viewModel
        let cardID = card.cardID
        let name = card.normalizedName
        _owned = Query(filter: #Predicate<OwnedCard> { $0.cardID == cardID })
        _sameName = Query(filter: #Predicate<CatalogCard> { $0.normalizedName == name && $0.cardID != cardID })
    }

    var body: some View {
        let set = setsByID[card.setID]
        let quantities = owned.reduce(into: [CardVariant: Int]()) { $0[$1.variant, default: 0] += $1.quantity }
        let total = quantities.values.reduce(0, +)
        List {
            Section {
                CardDetailHeaderView(card: card, set: set)
            }
            .listRowBackground(Color.clear)

            Section {
                ForEach(CardVariant.displayed(available: card.variants, owned: Array(quantities.keys)), id: \.self) { variant in
                    VariantStepperRow(variant: variant, quantity: quantities[variant, default: 0]) { quantity in
                        viewModel.setQuantity(quantity, variant: variant, of: card.collectible)
                    }
                }
            } header: {
                Text(.cardDetailOwnedCopiesHeader(total))
            } footer: {
                if let error = viewModel.actionError {
                    Text(error).foregroundStyle(.red)
                }
            }
            .listRowBackground(Color.themeSurface)

            Section(.cardDetailPlayabilityHeader) {
                CardPlayabilityRows(card: card, set: set, state: viewModel.detailsState) {
                    Task { await viewModel.loadDetails() }
                }
            }
            .listRowBackground(Color.themeSurface)

            if !printings.isEmpty {
                Section(.cardDetailOtherPrintingsHeader) {
                    OtherPrintingsRow(cards: printings, setsByID: setsByID)
                }
                .listRowBackground(Color.themeSurface)
            }
        }
        .themedGroupedList()
        .navigationTitle(card.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                FeatureButton(isFeatured: owned.contains { $0.isFeatured }, isEnabled: total > 0) {
                    viewModel.setFeatured($0)
                }
            }
        }
        .task(id: printingCandidateIDs) {
            await viewModel.loadPrintings(printingCandidateIDs)
        }
    }

    private var setsByID: [String: CatalogSet] {
        Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    /// Pokémon need the candidates' details to compare attacks; Trainers and Energy do not.
    private var printingCandidateIDs: [String] {
        guard card.category == .pokemon else { return [] }
        return sameName.filter { $0.detailsFetchedAt == nil }.map(\.cardID).sorted()
    }

    private var printings: [CatalogCard] {
        let matches: [CatalogCard]
        switch card.category {
        case .trainer?, .energy?:
            matches = sameName
        case .pokemon?:
            guard let key = card.functionalKey else { return [] }
            matches = sameName.filter { $0.functionalKey == key }
        case nil:
            return []
        }
        return matches.sorted {
            (setsByID[$0.setID]?.releaseDate ?? .distantPast, $1.cardID) > (setsByID[$1.setID]?.releaseDate ?? .distantPast, $0.cardID)
        }
    }
}
