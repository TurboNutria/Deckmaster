import Testing
@testable import Deckmaster

struct DeckValidatorTests {
    /// 60 cards that break no rule.
    nonisolated static let legalDeck: [DeckEntry] = [
        .pokemon("Dreepy", 4), .pokemon("Drakloak", 4, basic: false), .pokemon("Dragapult ex", 3, basic: false),
        .trainer("Arven", 4), .trainer("Iono", 4), .trainer("Ultra Ball", 4), .trainer("Rare Candy", 4),
        .trainer("Nest Ball", 4), .trainer("Buddy-Buddy Poffin", 4), .trainer("Night Stretcher", 4),
        .trainer("Boss's Orders", 4), .trainer("Counter Catcher", 4),
        .basicEnergy("Psychic Energy", 13),
    ]

    @Test func aLegalDeckHasNoIssues() {
        let validation = DeckValidator.validate(Self.legalDeck, format: .standard)

        #expect(validation.isValid)
        #expect(validation.notLegalCardIDs.isEmpty)
        #expect(!validation.hasCardsWithoutDetails)
    }

    @Test func needsExactlySixtyCards() {
        let deck = Self.legalDeck.dropLast() + [.basicEnergy("Psychic Energy", 12)]
        #expect(DeckValidator.validate(Array(deck), format: .standard).issues == [.cardCount(59)])
    }

    @Test func countsCopiesOfANameAcrossPrintings() {
        let deck = [DeckEntry.trainer("Iono", 3, id: "sv02-185"), .trainer("Iono", 2, id: "sv04.5-80"), .pokemon("Dreepy", 1)]
        #expect(DeckValidator.validate(deck, format: .standard).issues.contains(.tooManyCopies(name: "Iono", count: 5)))
    }

    @Test func basicEnergyHasNoCopyLimit() {
        let issues = DeckValidator.validate(Self.legalDeck, format: .standard).issues
        #expect(!issues.contains { if case .tooManyCopies = $0 { true } else { false } })
    }

    @Test func allowsOneACESpecWhateverItsName() {
        let deck = [
            DeckEntry.trainer("Prime Catcher", 1, traits: .aceSpec),
            .trainer("Master Ball", 1, traits: .aceSpec),
            .pokemon("Dreepy", 1),
        ]
        #expect(DeckValidator.validate(deck, format: .standard).issues.contains(.tooManyAceSpecs(2)))
    }

    @Test func allowsOneRadiantWhateverItsName() {
        let deck = [DeckEntry.pokemon("Radiant Greninja", 1, traits: .radiant), .pokemon("Radiant Charizard", 1, traits: .radiant)]
        #expect(DeckValidator.validate(deck, format: .expanded).issues.contains(.tooManyRadiants(2)))
    }

    @Test func allowsOneCopyOfEachPrismStarName() {
        let deck = [DeckEntry.pokemon("Ditto ◇", 1, id: "sm8-154", traits: .prismStar), .pokemon("Ditto Prism Star", 1, id: "x", traits: .prismStar)]
        #expect(DeckValidator.validate(deck, format: .expanded).issues.contains(.tooManyPrismStarCopies(name: "Ditto ◇", count: 2)))
    }

    @Test func needsABasicPokemon() {
        let deck = Self.legalDeck.filter { $0.name != "Dreepy" } + [.trainer("Pokégear 3.0", 4)]
        #expect(DeckValidator.validate(deck, format: .standard).issues == [.noBasicPokemon])
    }

    @Test func aMissingBasicIsUnknownWhileDetailsAreMissing() {
        let deck = [DeckEntry(cardID: "x", name: "Dreepy", count: 60)]
        let validation = DeckValidator.validate(deck, format: .standard)

        #expect(validation.hasCardsWithoutDetails)
        #expect(!validation.issues.contains(.noBasicPokemon))
    }

    @Test func flagsCardsNotLegalInTheDeckFormat() {
        let deck = Self.legalDeck.filter { $0.name != "Arven" } + [
            .trainer("Lysandre", 3, id: "flf-90", standard: .notLegal),
            .trainer("Brand New Card", 1, id: "new-1", standard: .notConfirmed),
        ]

        let standard = DeckValidator.validate(deck, format: .standard)
        #expect(standard.issues == [.notLegal(copies: 3, format: .standard)])
        #expect(standard.notLegalCardIDs == ["flf-90"])
        #expect(standard.unconfirmedCardIDs == ["new-1"])

        #expect(DeckValidator.validate(deck, format: .expanded).isValid)
    }

    @Test(arguments: PTCGLCodecTests.limitlessLists)
    func realTopListsBreakNoRuleKnownFromNames(fixture: String) throws {
        let list = PTCGLCodec.decode(try Fixture.text(fixture)).list
        let deck = list.entries.map {
            DeckEntry(cardID: "\($0.reference!.setCode)-\($0.reference!.number)", name: $0.name, count: $0.count,
                      traits: CardTraits.of(cardID: "", name: $0.name, category: nil))
        }

        #expect(DeckValidator.validate(deck, format: .standard).issues.isEmpty)
    }
}
