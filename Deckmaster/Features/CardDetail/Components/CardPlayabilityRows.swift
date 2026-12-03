import SwiftUI

struct CardPlayabilityRows: View {
    private enum Constants {
        static let errorSpacing: CGFloat = 8
    }

    let card: CatalogCard
    let set: CatalogSet?
    /// Keeps a rotated Trainer or Energy legal when a reprint is.
    let reprints: LegalReprints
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
            LabeledContent(.cardDetailStandardLabel) { Text(text(in: .standard)) }
            LabeledContent(.cardDetailExpandedLabel) { Text(text(in: .expanded)) }
            if let mark = card.regulationMark {
                LabeledContent(.cardDetailRegulationMarkLabel) { Text(verbatim: mark) }
            }
        }
    }

    private func text(in format: GameFormat) -> LocalizedStringResource {
        if card.isBanned(in: format) { return .cardDetailBannedValue }
        let legality = card.legality(in: format, setReleaseDate: set?.releaseDate, now: .now, reprints: reprints)
        switch legality {
        case .legal:
            let isLegalOnItsOwn = card.legality(in: format, setReleaseDate: set?.releaseDate, now: .now, reprints: .none) == .legal
            return isLegalOnItsOwn ? .cardDetailLegalValue : .cardDetailLegalThroughReprintValue
        case .notLegal: return .cardDetailNotLegalValue
        case .notConfirmed: return .cardDetailNotConfirmedValue
        }
    }
}
