import Foundation

/// The sheets the Play root opens, one at a time.
enum PlaySheet: Identifiable {
    /// A casual match, or the next round of a tournament in progress.
    case logMatch(tournamentID: UUID?)
    case newTournament

    var id: String {
        switch self {
        case .logMatch(let tournamentID): "match-\(tournamentID?.uuidString ?? "")"
        case .newTournament: "tournament"
        }
    }
}
