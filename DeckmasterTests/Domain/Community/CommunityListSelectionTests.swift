import Foundation
import Testing
@testable import Deckmaster

struct CommunityListSelectionTests {
    @Test func keepsOnlyTopCutFinishesWithFullLists() {
        let picked = CommunityListSelection.pick([
            .sample(tournamentID: "a", placing: 1),
            .sample(tournamentID: "b", placing: 16),
            .sample(tournamentID: "c", placing: 17),
            .sample(tournamentID: "d", placing: 2, cardCount: 40),
        ])
        #expect(picked.map(\.tournamentID) == ["a", "b"])
    }

    @Test func capsEachArchetypeAndFormatSeparately() {
        let drafts = (1...5).map { CommunityDeckListDraft.sample(tournamentID: "s\($0)", placing: $0) }
            + (1...3).map { CommunityDeckListDraft.sample(format: .expanded, tournamentID: "e\($0)", placing: $0) }
            + [.sample(archetypeID: "gardevoir-ex", tournamentID: "g", placing: 9)]

        let picked = CommunityListSelection.pick(drafts, perArchetype: 2)

        #expect(picked.map(\.tournamentID) == ["e1", "e2", "s1", "s2", "g"])
    }

    @Test func breaksPlacingTiesByEventSizeThenDate() {
        let older = Date(timeIntervalSince1970: 1_700_000_000)
        let newer = Date(timeIntervalSince1970: 1_800_000_000)
        let picked = CommunityListSelection.pick([
            .sample(tournamentID: "small", placing: 1, playerCount: 20, date: newer),
            .sample(tournamentID: "old", placing: 1, playerCount: 90, date: older),
            .sample(tournamentID: "new", placing: 1, playerCount: 90, date: newer),
            .sample(tournamentID: "second", placing: 2, playerCount: 500, date: newer),
        ])
        #expect(picked.map(\.tournamentID) == ["new", "old", "small", "second"])
    }
}
