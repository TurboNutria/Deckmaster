import SwiftUI

struct CardPlayabilityRows: View {
    private enum Constants {
        static let errorSpacing: CGFloat = 8
    }

    let card: CatalogCard
    let set: CatalogSet?
    let state: LoadState
    let theme: CardTheme
    let onRetry: () -> Void

    var body: some View {
        if card.detailsFetchedAt == nil {
            switch state {
            case .failed(let message):
                VStack(alignment: .leading, spacing: Constants.errorSpacing) {
                    Text(message)
                    Button(.commonTryAgainButton, action: onRetry)
                        .buttonStyle(.borderless)
                        .tint(theme.accent)
                }
            default:
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        } else {
            LabeledContent(.cardDetailStandardLabel) { Text(standardText) }
            LabeledContent(.cardDetailExpandedLabel) { Text(card.isExpandedLegal == true ? .cardDetailLegalValue : .cardDetailNotLegalValue) }
            if let mark = card.regulationMark {
                LabeledContent(.cardDetailRegulationMarkLabel) { Text(verbatim: mark) }
            }
        }
        // Decks arrive in M2; until then no card can be in one.
        LabeledContent(.cardDetailInDecksLabel) { Text(.cardDetailNoDecksValue) }
    }

    private var standardText: LocalizedStringResource {
        let legality = StandardLegality.resolve(
            isLegal: card.isStandardLegal,
            regulationMark: card.regulationMark,
            setReleaseDate: set?.releaseDate,
            now: .now
        )
        switch legality {
        case .legal: return .cardDetailLegalValue
        case .notLegal: return .cardDetailNotLegalValue
        case .notConfirmed: return .cardDetailNotConfirmedValue
        }
    }
}
