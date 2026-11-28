import SwiftData
import SwiftUI

/// A round's deck, which its tournament sets: shown, not chosen.
struct TournamentDeckRow: View {
    private enum Constants {
        static let lockSymbol = "lock.fill"
    }

    @Query private var tournaments: [Tournament]

    init(tournamentID: UUID) {
        var descriptor = FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == tournamentID })
        descriptor.fetchLimit = 1
        _tournaments = Query(descriptor)
    }

    var body: some View {
        LabeledContent(.logMatchDeckLabel) {
            HStack {
                Text(deckText)
                Image(systemName: Constants.lockSymbol)
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
        }
    }

    private var deckText: String {
        guard let tournament = tournaments.first, !tournament.deckName.isEmpty else {
            return String(localized: .logMatchNoDeckOption)
        }
        guard let number = tournament.version?.number else { return tournament.deckName }
        return [tournament.deckName, String(localized: .deckDetailVersionLabel(number))].joined(separator: TextSeparator.middleDot)
    }
}
