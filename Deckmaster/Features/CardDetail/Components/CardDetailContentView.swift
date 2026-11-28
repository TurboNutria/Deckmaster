import SwiftData
import SwiftUI

struct CardDetailContentView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 32
        static let horizontalPadding: CGFloat = 16
        static let topPadding: CGFloat = 32
        static let bottomPadding: CGFloat = 24
        /// Keeps rows readable on iPad and Mac, where a List would add margins.
        static let maxContentWidth: CGFloat = 700
    }

    let card: CatalogCard
    let viewModel: CardDetailViewModel

    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]
    @Query private var sameName: [CatalogCard]
    @State private var headerGeometry = CardHeaderGeometry()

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
        let theme = CardTheme(hue: card.hue)
        ScrollView {
            GlassEffectContainer {
                VStack(spacing: Constants.sectionSpacing) {
                    CardDetailHeaderView(card: card, set: set, theme: theme)
                        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                            headerGeometry.bottom = $0
                        }

                    CardDetailSection(title: Text(.cardDetailOwnedCopiesHeader(total)), titleStyle: theme.secondaryText) {
                        ForEach(CardVariant.displayed(available: card.variants, owned: Array(quantities.keys)), id: \.self) { variant in
                            VariantStepperRow(variant: variant, quantity: quantities[variant, default: 0]) { quantity in
                                viewModel.setQuantity(quantity, variant: variant, of: card.collectible)
                            }
                        }
                    } footer: {
                        if let error = viewModel.actionError {
                            Text(error).foregroundStyle(.red)
                        }
                    }

                    CardDetailSection(title: Text(.cardDetailPlayabilityHeader), titleStyle: theme.secondaryText) {
                        CardPlayabilityRows(card: card, set: set, state: viewModel.detailsState, theme: theme) {
                            Task { await viewModel.loadDetails() }
                        }
                    }

                    if !printings.isEmpty {
                        CardDetailSection(title: Text(.cardDetailOtherPrintingsHeader), titleStyle: theme.secondaryText) {
                            OtherPrintingsRow(cards: printings, setsByID: setsByID, labelStyle: theme.secondaryText)
                        }
                    }
                }
                .labeledContentStyle(CardDetailLabeledContentStyle(valueStyle: theme.secondaryText))
                .padding(.horizontal, Constants.horizontalPadding)
                .padding(.top, Constants.topPadding)
                .padding(.bottom, Constants.bottomPadding)
                .frame(maxWidth: Constants.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
        }
        .background {
            CardDetailBackdropView(imageBaseURL: card.imageBaseURL, theme: theme, headerGeometry: headerGeometry)
        }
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
