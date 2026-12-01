import Foundation
@testable import Deckmaster

extension CommunityDeckListDraft {
    /// A 60-card list unless `cardCount` says otherwise: 4 Dreepy and Iono to make it up.
    static func sample(
        archetypeID: String = "dragapult-ex",
        format: GameFormat = .standard,
        tournamentID: String = "t1",
        placing: Int = 1,
        playerCount: Int? = 64,
        date: Date = Date(timeIntervalSince1970: 1_800_000_000),
        cardCount: Int = 60
    ) -> CommunityDeckListDraft {
        CommunityDeckListDraft(
            archetypeID: archetypeID,
            format: format,
            tournamentID: tournamentID,
            tournamentName: "Cup \(tournamentID)",
            tournamentDate: date,
            playerCount: playerCount,
            placing: placing,
            record: WinLossRecord(wins: 5, losses: 1),
            list: DeckList(entries: [
                DeckListEntry(count: 4, name: "Dreepy", reference: PrintingReference(setCode: "TWM", number: "128"), section: .pokemon),
                DeckListEntry(count: cardCount - 4, name: "Iono", reference: PrintingReference(setCode: "PAL", number: "185"), section: .trainer),
            ])
        )
    }
}
