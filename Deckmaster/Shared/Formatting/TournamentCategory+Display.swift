import Foundation

nonisolated extension TournamentCategory {
    var title: LocalizedStringResource {
        switch self {
        case .leagueChallenge: .tournamentCategoryLeagueChallengeLabel
        case .leagueCup: .tournamentCategoryLeagueCupLabel
        case .regional: .tournamentCategoryRegionalLabel
        case .international: .tournamentCategoryInternationalLabel
        case .worlds: .tournamentCategoryWorldsLabel
        case .online: .tournamentCategoryOnlineLabel
        }
    }
}
