import Foundation

/// What a community list row and preview say about where the list came from.
struct CommunityListSummary: Equatable {
    let placing: Int
    let playerCount: Int?
    let tournamentName: String
    let tournamentDate: Date
    let record: WinLossRecord
    let cardCount: Int

    init(_ list: CachedDeckList) {
        placing = list.placing
        playerCount = list.playerCount
        tournamentName = list.tournamentName
        tournamentDate = list.tournamentDate
        record = list.record
        cardCount = list.cardCount
    }

    /// "2nd of 87", or "2nd" when the size isn't known.
    var placingText: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        let ordinal = formatter.string(from: NSNumber(value: placing)) ?? String(placing)
        guard let playerCount else { return ordinal }
        return String(localized: .tournamentPlacingOfLabel(ordinal, playerCount))
    }

    /// "Nov 30 · 6–1–0".
    var dateAndRecordText: String {
        [tournamentDate.formatted(.dateTime.month(.abbreviated).day()), record.recordText]
            .joined(separator: TextSeparator.middleDot)
    }
}
