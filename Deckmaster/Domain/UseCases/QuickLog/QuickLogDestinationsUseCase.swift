import Foundation

/// Where a deck's next quick match can go, the default first: its testing
/// session in progress, then its tournament in progress, then casual.
struct QuickLogDestinationsUseCase {
    private let shortcuts: any ShortcutsReading

    init(shortcuts: any ShortcutsReading) {
        self.shortcuts = shortcuts
    }

    func execute(deckID: UUID) throws -> [QuickLogDestination] {
        var destinations: [QuickLogDestination] = []
        if let session = try shortcuts.testingSessionInProgress(deckID: deckID) {
            destinations.append(.testing(session))
        }
        if let tournament = try shortcuts.tournamentInProgress(deckID: deckID) {
            destinations.append(.tournament(tournament))
        }
        destinations.append(.casual)
        return destinations
    }
}
