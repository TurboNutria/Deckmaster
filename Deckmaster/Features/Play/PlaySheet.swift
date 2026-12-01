import Foundation

/// The sheets the Play root opens, one at a time.
enum PlaySheet: Identifiable {
    /// A casual match, or the next round of a tournament in progress.
    case logMatch(tournamentID: UUID?)
    case logTestingMatch(sessionID: UUID)
    case newTournament
    case newTestingSession

    var id: String {
        switch self {
        case .logMatch(let tournamentID): "match-\(tournamentID?.uuidString ?? "")"
        case .logTestingMatch(let sessionID): "testing-match-\(sessionID.uuidString)"
        case .newTournament: "tournament"
        case .newTestingSession: "testing"
        }
    }
}
