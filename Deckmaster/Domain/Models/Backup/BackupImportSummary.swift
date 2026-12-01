/// What importing a backup adds. Import never replaces: what's already
/// here stays, and owned cards keep the higher quantity.
nonisolated struct BackupImportSummary: Hashable, Sendable {
    var addsProfile = false
    var decks = 0
    var matches = 0
    var tournaments = 0
    var testingSessions = 0
    var customArchetypes = 0
    var binders = 0
    /// Cards the collection didn't have.
    var ownedCardsAdded = 0
    /// Cards the backup has more copies of.
    var ownedCardsRaised = 0

    var isEmpty: Bool {
        !addsProfile && decks == 0 && matches == 0 && tournaments == 0 && testingSessions == 0
            && customArchetypes == 0 && binders == 0 && ownedCardsAdded == 0 && ownedCardsRaised == 0
    }
}
