import Foundation
import Testing
@testable import Deckmaster

struct DeckSuggestionEngineTests {
    // MARK: Evolution lines

    @Test func aStageOneWithoutItsBasicAsksForAsManyCopies() {
        let cards = [
            SuggestionCard(name: "Drakloak", count: 3, category: .pokemon, stage: "Stage1", evolvesFrom: "Dreepy"),
            filler(57),
        ]

        let suggestions = DeckSuggestionEngine.missingPreEvolutions(in: cards)

        #expect(suggestions == [
            .missingPreEvolution(card: "Drakloak", evolvesFrom: "Dreepy", fix: DeckFix(line: DeckListEntry(count: 3, name: "Dreepy", reference: nil, section: .pokemon))),
        ])
    }

    @Test func rareCandyCoversAMissingStageOne() {
        let cards = [
            SuggestionCard(name: "Dreepy", count: 4, category: .pokemon, traits: .basicPokemon, stage: "Basic"),
            SuggestionCard(name: "Dragapult ex", count: 3, category: .pokemon, stage: "Stage2", evolvesFrom: "Drakloak"),
            SuggestionCard(name: "Rare Candy", count: 4, category: .trainer),
        ]
        #expect(DeckSuggestionEngine.missingPreEvolutions(in: cards).isEmpty)
    }

    @Test func withoutRareCandyAStageTwoNeedsItsStageOne() {
        let cards = [
            SuggestionCard(name: "Dreepy", count: 4, category: .pokemon, traits: .basicPokemon, stage: "Basic"),
            SuggestionCard(name: "Dragapult ex", count: 3, category: .pokemon, stage: "Stage2", evolvesFrom: "Drakloak"),
        ]
        #expect(DeckSuggestionEngine.missingPreEvolutions(in: cards).map(\.id) == ["evolution-drakloak"])
    }

    @Test func cardsEvolvingFromTheSameMissingNameAskOnceUpToFour() {
        let cards = [
            SuggestionCard(name: "Drakloak", count: 3, category: .pokemon, stage: "Stage1", evolvesFrom: "Dreepy"),
            SuggestionCard(name: "Drakloak", count: 2, category: .pokemon, stage: "Stage1", evolvesFrom: "Dreepy"),
        ]
        let suggestions = DeckSuggestionEngine.missingPreEvolutions(in: cards)
        #expect(suggestions.count == 1)
        #expect(suggestions.first?.fix?.copies == 4)
    }

    @Test func namesMatchWithoutAccentsOrCase() {
        let cards = [
            SuggestionCard(name: "FLABÉBÉ", count: 2, category: .pokemon, traits: .basicPokemon, stage: "Basic"),
            SuggestionCard(name: "Floette", count: 2, category: .pokemon, stage: "Stage1", evolvesFrom: "Flabébé"),
        ]
        #expect(DeckSuggestionEngine.missingPreEvolutions(in: cards).isEmpty)
    }

    // MARK: Opening hand

    @Test func theChanceOfNoBasicIsHypergeometric() {
        #expect(abs(DeckSuggestionEngine.chanceOfNoBasic(basics: 10, deckSize: 60) - 0.2586) < 0.001)
        #expect(DeckSuggestionEngine.chanceOfNoBasic(basics: 0, deckSize: 60) == 1)
        #expect(DeckSuggestionEngine.chanceOfNoBasic(basics: 54, deckSize: 60) == 0)
    }

    @Test func fewBasicsAreFlaggedAndEnoughAreNot() {
        let few = [SuggestionCard(name: "Dreepy", count: 7, category: .pokemon, traits: .basicPokemon, stage: "Basic"), filler(53)]
        let enough = [SuggestionCard(name: "Dreepy", count: 10, category: .pokemon, traits: .basicPokemon, stage: "Basic"), filler(50)]

        guard case .mulliganRisk(let basics, let chance)? = DeckSuggestionEngine.mulliganRisk(in: few) else {
            Issue.record("Expected a mulligan suggestion")
            return
        }
        #expect(basics == 7)
        #expect(chance > 0.38 && chance < 0.40)
        #expect(DeckSuggestionEngine.mulliganRisk(in: enough) == nil)
    }

    @Test func cardsWithoutDetailsHoldTheMulliganCheckBack() {
        let cards = [
            SuggestionCard(name: "Dreepy", count: 4, category: .pokemon, traits: .basicPokemon, stage: "Basic"),
            SuggestionCard(name: "Mystery", count: 56),
        ]
        #expect(DeckSuggestionEngine.mulliganRisk(in: cards) == nil)
    }

    // MARK: Staples

    @Test func aCardMostListsPlayMoreOfIsAStaple() {
        let lists = (1...10).map { index in
            list(["Rare Candy": index <= 8 ? (index <= 5 ? 4 : 3) : 0, "Iono": 4])
        }
        let cards = [SuggestionCard(name: "Rare Candy", count: 2, category: .trainer), SuggestionCard(name: "Iono", count: 4, category: .trainer)]

        let suggestions = DeckSuggestionEngine.staples(for: cards, from: lists)

        // Counts among the 8 lists playing it: 3,3,3,4,4,4,4,4 → lower median 4.
        #expect(suggestions == [
            .staple(
                name: "Rare Candy", listsPlaying: 8, listCount: 10, typicalCount: 4, deckCount: 2,
                fix: DeckFix(line: DeckListEntry(count: 2, name: "Rare Candy", reference: PrintingReference(setCode: "SVI", number: "191"), section: .trainer))
            ),
        ])
    }

    @Test func aFullDeckCutsWhatTheListsBackLeast() {
        // Every list: 4 Rare Candy, 4 Iono, 2 Judge, 50 Energy. None plays Tech Card.
        let lists = (1...5).map { _ in list(["Rare Candy": 4, "Iono": 4, "Judge": 2, "Psychic Energy": 50]) }
        let cards = [
            SuggestionCard(name: "Rare Candy", count: 1, category: .trainer),
            SuggestionCard(name: "Iono", count: 4, category: .trainer),
            SuggestionCard(name: "Judge", count: 3, category: .trainer),
            SuggestionCard(name: "Tech Card", count: 2, category: .trainer),
            SuggestionCard(name: "Psychic Energy", count: 50, category: .energy),
        ]

        let fix = DeckSuggestionEngine.staples(for: cards, from: lists).first?.fix

        #expect(fix?.copies == 3)
        #expect(fix?.cuts == [DeckFix.Cut(name: "Tech Card", count: 2), DeckFix.Cut(name: "Judge", count: 1)])
    }

    @Test func basicEnergyIsCutLast() {
        // No list plays Darkness Energy or Tech Card; the energy still goes last.
        let lists = (1...5).map { _ in list(["Rare Candy": 4, "Psychic Energy": 56]) }
        let cards = [
            SuggestionCard(name: "Rare Candy", count: 2, category: .trainer),
            SuggestionCard(name: "Basic Darkness Energy", count: 3, category: .energy, traits: .basicEnergy),
            SuggestionCard(name: "Tech Card", count: 1, category: .trainer),
            SuggestionCard(name: "Psychic Energy", count: 54, category: .energy, traits: .basicEnergy),
        ]

        let fix = DeckSuggestionEngine.staples(for: cards, from: lists).first?.fix

        #expect(fix?.cuts == [DeckFix.Cut(name: "Tech Card", count: 1), DeckFix.Cut(name: "Basic Darkness Energy", count: 1)])
    }

    @Test func aDeckUnderSixtyCutsNothing() {
        let lists = (1...5).map { _ in list(["Rare Candy": 4]) }
        let cards = [SuggestionCard(name: "Rare Candy", count: 1, category: .trainer), SuggestionCard(name: "Tech Card", count: 50, category: .trainer)]
        #expect(DeckSuggestionEngine.staples(for: cards, from: lists).first?.fix?.cuts == [])
    }

    @Test func twoStaplesDontCutTheSameCopies() {
        let lists = (1...5).map { _ in list(["Rare Candy": 4, "Iono": 4, "Psychic Energy": 52]) }
        let cards = [
            SuggestionCard(name: "Rare Candy", count: 3, category: .trainer),
            SuggestionCard(name: "Iono", count: 3, category: .trainer),
            SuggestionCard(name: "Tech Card", count: 2, category: .trainer),
            SuggestionCard(name: "Psychic Energy", count: 52, category: .energy),
        ]

        let cuts = DeckSuggestionEngine.staples(for: cards, from: lists).map { $0.fix?.cuts ?? [] }

        #expect(cuts == [[DeckFix.Cut(name: "Tech Card", count: 1)], [DeckFix.Cut(name: "Tech Card", count: 1)]])
    }

    @Test func printingsOfTheSameNameCountTogether() {
        let lists = (1...3).map { _ in list(["Iono": 4]) }
        let cards = [SuggestionCard(name: "Iono", count: 2, category: .trainer), SuggestionCard(name: "Iono", count: 2, category: .trainer)]
        #expect(DeckSuggestionEngine.staples(for: cards, from: lists).isEmpty)
    }

    @Test func rareCardsAndTooFewListsSuggestNothing() {
        let tech = (1...10).map { index in list(["Iono": 4, "Tech Card": index <= 6 ? 1 : 0]) }
        #expect(DeckSuggestionEngine.staples(for: [], from: tech).map(\.title) == ["Iono"])
        #expect(DeckSuggestionEngine.staples(for: [], from: Array(tech.prefix(2))).isEmpty)
    }

    @Test func atMostFiveStaplesMostPlayedFirst() {
        // F is in every list; A to E in 9 of 10, then by name.
        let lists = (1...10).map { index in
            list(Dictionary(uniqueKeysWithValues: ["A", "B", "C", "D", "E"].map { ($0, index <= 9 ? 1 : 0) } + [("F", 1)]))
        }
        #expect(DeckSuggestionEngine.staples(for: [], from: lists).map(\.title) == ["F", "A", "B", "C", "D"])
    }

    @Test func anEmptyDeckGetsNoSuggestions() {
        #expect(DeckSuggestionEngine.suggestions(for: [], communityLists: (1...5).map { _ in list(["Iono": 4]) }).isEmpty)
    }

    // MARK: Helpers

    private func filler(_ count: Int) -> SuggestionCard {
        SuggestionCard(name: "Iono", count: count, category: .trainer)
    }

    /// Zero leaves the card out of the list.
    private func list(_ counts: [String: Int]) -> DeckList {
        DeckList(entries: counts.sorted { $0.key < $1.key }.compactMap { name, count in
            guard count > 0 else { return nil }
            let reference = name == "Rare Candy" ? PrintingReference(setCode: "SVI", number: "191") : nil
            return DeckListEntry(count: count, name: name, reference: reference, section: .trainer)
        })
    }
}
