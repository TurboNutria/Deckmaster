/// Sheets that menu commands open from anywhere in the app, over the
/// whole window instead of over one page.
enum AppSheet: Identifiable {
    case newDeck
    /// A PTCGL list from the clipboard, straight to the import review.
    case newDeckFromList(String)
    case logMatch
    case newTournament
    case newTestingSession
    case backup

    var id: String {
        switch self {
        case .newDeck: "newDeck"
        case .newDeckFromList: "newDeckFromList"
        case .logMatch: "logMatch"
        case .newTournament: "newTournament"
        case .newTestingSession: "newTestingSession"
        case .backup: "backup"
        }
    }
}
