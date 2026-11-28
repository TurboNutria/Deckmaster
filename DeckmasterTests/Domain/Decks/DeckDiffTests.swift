import Testing
@testable import Deckmaster

struct DeckDiffTests {
    @Test func listsAddedRemovedAndChangedCardsInListOrder() {
        let old: [DeckEntry] = [.pokemon("Dreepy", 4), .trainer("Iono", 4), .trainer("Arven", 3), .basicEnergy("Psychic Energy", 8)]
        let new: [DeckEntry] = [.pokemon("Dreepy", 4), .trainer("Iono", 3), .trainer("Boss's Orders", 2), .basicEnergy("Psychic Energy", 9), .pokemon("Duskull", 2)]

        #expect(DeckDiff.changes(from: old, to: new) == [
            DeckChange(name: "Duskull", category: .pokemon, oldCount: 0, newCount: 2),
            DeckChange(name: "Arven", category: .trainer, oldCount: 3, newCount: 0),
            DeckChange(name: "Boss's Orders", category: .trainer, oldCount: 0, newCount: 2),
            DeckChange(name: "Iono", category: .trainer, oldCount: 4, newCount: 3),
            DeckChange(name: "Psychic Energy", category: .energy, oldCount: 8, newCount: 9),
        ])
    }

    @Test func swappingAPrintingIsNotAChange() {
        let old: [DeckEntry] = [.trainer("Iono", 4, id: "pal-185")]
        let new: [DeckEntry] = [.trainer("Iono", 2, id: "pal-185"), .trainer("Iono", 2, id: "paf-80")]
        #expect(DeckDiff.changes(from: old, to: new).isEmpty)
    }

    @Test func cardsWithoutDetailsAreComparedByPrinting() {
        let old = [DeckEntry(cardID: "a-1", name: "Mystery", count: 2)]
        let new = [DeckEntry(cardID: "b-1", name: "Mystery", count: 2)]

        let changes = DeckDiff.changes(from: old, to: new)
        #expect(changes.count == 2)
        #expect(Set(changes.map(\.delta)) == [-2, 2])
    }

    @Test func eachChangeKnowsItsKind() {
        #expect(DeckChange(name: "Iono", category: .trainer, oldCount: 0, newCount: 2).kind == .added)
        #expect(DeckChange(name: "Iono", category: .trainer, oldCount: 2, newCount: 0).kind == .removed)
        #expect(DeckChange(name: "Iono", category: .trainer, oldCount: 2, newCount: 4).kind == .changed)
    }
}
