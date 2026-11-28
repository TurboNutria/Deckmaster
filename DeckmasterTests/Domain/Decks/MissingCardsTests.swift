import Testing
@testable import Deckmaster

struct MissingCardsTests {
    private let iono = FunctionalKey.trainer(name: "Iono")

    @Test func coversWhatIsOwnedAndGreysTheRest() {
        let missing = MissingCards(
            deck: [.trainer("Iono", 4, id: "pal-185")],
            owned: [OwnedCopies(cardID: "pal-185", functionalKey: iono, quantity: 2)]
        )

        #expect(missing["pal-185"] == CardAvailability(owned: 2, needed: 4))
        #expect(missing.missingCount == 2)
        #expect(!missing.isComplete)
    }

    @Test func anyReprintCounts() {
        let missing = MissingCards(
            deck: [.trainer("Iono", 4, id: "pal-185")],
            owned: [OwnedCopies(cardID: "paf-80", functionalKey: iono, quantity: 4)]
        )
        #expect(missing.isComplete)
    }

    @Test func theExactPrintingIsCoveredFirst() {
        let missing = MissingCards(
            deck: [.trainer("Iono", 2, id: "pal-185"), .trainer("Iono", 2, id: "paf-80")],
            owned: [OwnedCopies(cardID: "paf-80", functionalKey: iono, quantity: 2)]
        )

        #expect(missing["paf-80"] == CardAvailability(owned: 2, needed: 2))
        #expect(missing["pal-185"] == CardAvailability(owned: 0, needed: 2))
    }

    @Test func aCopyCountsOnceWithinADeck() {
        let missing = MissingCards(
            deck: [.trainer("Iono", 2, id: "pal-185"), .trainer("Iono", 2, id: "paf-80")],
            owned: [OwnedCopies(cardID: "svp-1", functionalKey: iono, quantity: 3)]
        )
        #expect(missing.missingCount == 1)
    }

    @Test func ownedRowsOfTheSameCardAddUp() {
        let missing = MissingCards(
            deck: [.trainer("Iono", 4, id: "pal-185")],
            owned: [
                OwnedCopies(cardID: "pal-185", functionalKey: iono, quantity: 1),
                OwnedCopies(cardID: "pal-185", functionalKey: iono, quantity: 3),
            ]
        )
        #expect(missing.isComplete)
    }

    @Test func copiesWithoutAKeyOnlyCountForTheirPrinting() {
        let owned = [OwnedCopies(cardID: "paf-80", functionalKey: nil, quantity: 4)]

        #expect(MissingCards(deck: [.trainer("Iono", 4, id: "pal-185")], owned: owned).missingCount == 4)
        #expect(MissingCards(deck: [.trainer("Iono", 4, id: "paf-80")], owned: owned).isComplete)
    }

    @Test func exactCopiesUsedByOneEntryAreNotReusedAsReprints() {
        let missing = MissingCards(
            deck: [.trainer("Iono", 4, id: "paf-80"), .trainer("Iono", 1, id: "pal-185")],
            owned: [OwnedCopies(cardID: "paf-80", functionalKey: iono, quantity: 4)]
        )
        #expect(missing["pal-185"] == CardAvailability(owned: 0, needed: 1))
    }

    @Test func aCardWithoutDetailsIsMissingUnlessItsPrintingIsOwned() {
        let missing = MissingCards(deck: [DeckEntry(cardID: "x-1", name: "Mystery", count: 2)], owned: [])
        #expect(missing["x-1"] == CardAvailability(owned: 0, needed: 2))
    }
}
