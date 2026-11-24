import DeckmasterDomain
import SwiftUI

struct CardPlayabilityRows: View {
    let card: CatalogCard
    let set: CatalogSet?
    let state: LoadState
    let onRetry: () -> Void

    var body: some View {
        if card.detailsFetchedAt == nil {
            switch state {
            case .failed(let message):
                VStack(alignment: .leading, spacing: 8) {
                    Text(message)
                    Button("Try again", action: onRetry)
                        .buttonStyle(.borderless)
                }
            default:
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        } else {
            LabeledContent("Standard") { Text(standardText) }
            LabeledContent("Expanded") { Text(card.isExpandedLegal == true ? "Legal" : "Not legal") }
            if let mark = card.regulationMark {
                LabeledContent("Regulation mark") { Text(verbatim: mark) }
            }
        }
        // Decks arrive in M2; until then no card can be in one.
        LabeledContent("In decks") { Text("Not in any deck") }
    }

    private var standardText: LocalizedStringResource {
        let legality = StandardLegality.resolve(
            isLegal: card.isStandardLegal,
            regulationMark: card.regulationMark,
            setReleaseDate: set?.releaseDate,
            now: .now
        )
        switch legality {
        case .legal: return "Legal"
        case .notLegal: return "Not legal"
        case .notConfirmed: return "Not confirmed yet"
        }
    }
}
