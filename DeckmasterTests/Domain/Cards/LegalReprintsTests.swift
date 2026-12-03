import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct LegalReprintsTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let ultraBallText = "You can use this card only if you discard 2 other cards from your hand. Search your deck for a Pokémon, reveal it, and put it into your hand. Then, shuffle your deck."
    private let context: ModelContext

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    // MARK: Matching

    @Test func theSameTextIsLegal() {
        let reprints = LegalReprints(printings: [printing("sv01-196", "ultra ball", effect: ultraBallText)])
        #expect(reprints.legality(of: "sm1-135", normalizedName: "ultra ball", effect: ultraBallText, in: .standard) == .legal)
    }

    @Test func caseSpacingAndPunctuationDontMatter() {
        let reprints = LegalReprints(printings: [printing("sv01-196", "ultra ball", effect: ultraBallText)])
        let reformatted = ultraBallText.uppercased().replacing(",", with: "").replacing(" ", with: "  ")
        #expect(reprints.legality(of: "sm1-135", normalizedName: "ultra ball", effect: reformatted, in: .standard) == .legal)
    }

    @Test func differentTextIsOnlyNotConfirmed() {
        let reprints = LegalReprints(printings: [printing("sv01-001", "potion", effect: "Heal 30 damage from 1 of your Pokémon.")])
        let old = reprints.legality(of: "base1-94", normalizedName: "potion", effect: "Remove up to 2 damage counters from 1 of your Pokémon.", in: .standard)
        #expect(old == .notConfirmed, "It may be reworded or have errata")
    }

    @Test func aReprintWithoutTextIsOnlyNotConfirmed() {
        let reprints = LegalReprints(printings: [printing("sv01-196", "ultra ball", effect: nil)])
        #expect(reprints.legality(of: "sm1-135", normalizedName: "ultra ball", effect: ultraBallText, in: .standard) == .notConfirmed)
        #expect(reprints.printingsWithoutText(of: "sm1-135", normalizedName: "ultra ball", in: .standard) == ["sv01-196"])
    }

    @Test func onlyOtherPrintingsLegalInTheFormatCount() {
        let reprints = LegalReprints(printings: [
            printing("sm1-135", "ultra ball", effect: ultraBallText),
            printing("xy1-122", "ultra ball", effect: ultraBallText, formats: [.expanded]),
        ])
        #expect(reprints.legality(of: "sm1-135", normalizedName: "ultra ball", effect: ultraBallText, in: .standard) == nil, "Itself")
        #expect(reprints.legality(of: "sm1-135", normalizedName: "ultra ball", effect: ultraBallText, in: .expanded) == .legal)
        #expect(reprints.legality(of: "sm1-135", normalizedName: "nest ball", effect: ultraBallText, in: .standard) == nil)
    }

    // MARK: Catalog

    @Test func aRotatedTrainerIsLegalThroughItsReprint() {
        let old = card("sm1-135", "Ultra Ball", category: .trainer, effect: ultraBallText, standard: false)
        let new = card("sv01-196", "Ultra Ball", category: .trainer, effect: ultraBallText, standard: true)
        let reprints = LegalReprints(catalog: [old, new], sets: [])

        #expect(old.legality(in: .standard, setReleaseDate: nil, now: now, reprints: .none) == .notLegal)
        #expect(old.legality(in: .standard, setReleaseDate: nil, now: now, reprints: reprints) == .legal)
        #expect(old.reprintsNeedingDetails(in: .standard, setReleaseDate: nil, now: now, reprints: reprints).isEmpty)
    }

    @Test func aReprintWithoutDetailsUsesItsSetAndAsksForThem() {
        let old = card("sm1-135", "Ultra Ball", category: .trainer, effect: ultraBallText, standard: false)
        let new = CatalogCard(cardID: "sv01-196", setID: "sv01", localID: "196", name: "Ultra Ball", sortIndex: 0)
        let legalSet = CatalogSet(setID: "sv01", name: "Scarlet & Violet")
        legalSet.isStandardLegal = true
        let reprints = LegalReprints(catalog: [old, new], sets: [legalSet])

        #expect(old.legality(in: .standard, setReleaseDate: nil, now: now, reprints: reprints) == .notConfirmed)
        #expect(old.reprintsNeedingDetails(in: .standard, setReleaseDate: nil, now: now, reprints: reprints) == ["sv01-196"])
    }

    @Test func aBanStillWins() {
        let old = card("xy7-75", "Hex Maniac", category: .trainer, effect: "Text", expanded: false)
        let other = card("xy7-75a", "Hex Maniac", category: .trainer, effect: "Text", expanded: true)
        let reprints = LegalReprints(catalog: [old, other], sets: [])

        #expect(old.legality(in: .expanded, setReleaseDate: nil, now: now, reprints: reprints) == .notLegal)
    }

    @Test func pokemonAreLeftAsTheyAre() {
        let old = card("sm1-1", "Pikachu", category: .pokemon, effect: nil, standard: false)
        let new = card("sv01-1", "Pikachu", category: .pokemon, effect: nil, standard: true)
        let reprints = LegalReprints(catalog: [old, new], sets: [])

        #expect(old.legality(in: .standard, setReleaseDate: nil, now: now, reprints: reprints) == .notLegal)
    }

    @Test func theDeckPageDoesntFlagARotatedPrintWithALegalReprint() {
        let old = card("sm1-135", "Ultra Ball", category: .trainer, effect: ultraBallText, standard: false)
        let new = card("sv01-196", "Ultra Ball", category: .trainer, effect: ultraBallText, standard: true)
        let row = DeckCard(cardID: "sm1-135", name: "Ultra Ball", count: 4, position: 0)
        context.insert(row)

        let data = DeckDetailViewData(cards: [row], catalog: [old], sameName: [old, new], sets: [], owned: [], format: .standard, now: now)

        #expect(data.validation.notLegalCardIDs.isEmpty)
        #expect(!data.sections[0].cells[0].isNotLegal)
    }

    // MARK: Helpers

    private func printing(_ cardID: String, _ name: String, effect: String?, formats: Set<GameFormat> = [.standard, .expanded]) -> LegalReprints.Printing {
        LegalReprints.Printing(cardID: cardID, normalizedName: name, effect: effect, formats: formats)
    }

    private func card(_ id: String, _ name: String, category: CardCategory, effect: String?, standard: Bool = false, expanded: Bool = true) -> CatalogCard {
        let parts = id.split(separator: "-", maxSplits: 1).map(String.init)
        let card = CatalogCard(cardID: id, setID: parts[0], localID: parts[1], name: name, sortIndex: 0)
        card.categoryRaw = category.rawValue
        card.effect = effect
        card.regulationMark = "D"
        card.isStandardLegal = standard
        card.isExpandedLegal = expanded
        card.detailsFetchedAt = now
        context.insert(card)
        return card
    }
}
