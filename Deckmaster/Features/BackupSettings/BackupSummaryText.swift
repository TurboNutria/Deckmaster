import Foundation

extension BackupImportSummary {
    /// "3 decks, 120 matches and 2 tournaments".
    var listText: String {
        var parts: [String] = []
        if addsProfile { parts.append(String(localized: .backupSummaryProfile)) }
        if decks > 0 { parts.append(String(localized: .backupSummaryDecks(decks))) }
        if matches > 0 { parts.append(String(localized: .backupSummaryMatches(matches))) }
        if tournaments > 0 { parts.append(String(localized: .backupSummaryTournaments(tournaments))) }
        if testingSessions > 0 { parts.append(String(localized: .backupSummaryTestingSessions(testingSessions))) }
        if customArchetypes > 0 { parts.append(String(localized: .backupSummaryArchetypes(customArchetypes))) }
        if binders > 0 { parts.append(String(localized: .backupSummaryBinders(binders))) }
        if ownedCardsAdded > 0 { parts.append(String(localized: .backupSummaryCardsAdded(ownedCardsAdded))) }
        if ownedCardsRaised > 0 { parts.append(String(localized: .backupSummaryCardsRaised(ownedCardsRaised))) }
        return parts.formatted(.list(type: .and))
    }
}
