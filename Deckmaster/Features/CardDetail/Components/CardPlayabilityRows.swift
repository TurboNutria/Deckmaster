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
            LabeledContent(.cardDetailExpandedLabel) { Text(expandedText) }
            if let mark = card.regulationMark {
                LabeledContent(.cardDetailRegulationMarkLabel) { Text(verbatim: mark) }
            }
        }
    }

    private var expandedText: LocalizedStringResource {
        if card.isBanned(in: .expanded) { return .cardDetailBannedValue }
        return card.isExpandedLegal == true ? .cardDetailLegalValue : .cardDetailNotLegalValue
    }

    private var standardText: LocalizedStringResource {
        let legality = CardLegality.resolve(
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
