import Foundation

/// Sheets that menu commands open from anywhere in the app, over the
/// whole window instead of over one page.
enum AppSheet: String, Identifiable {
    case newDeck
    case logMatch
    case newTournament
    case newTestingSession
    case backup

    var id: String { rawValue }
}
