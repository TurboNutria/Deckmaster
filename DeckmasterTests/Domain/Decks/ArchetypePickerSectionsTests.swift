import Testing
@testable import Deckmaster

struct ArchetypePickerSectionsTests {
    private let custom = [ArchetypeChoice(id: "custom-1", name: "Zekrom Box"), ArchetypeChoice(id: "custom-2", name: "Alakazam Rogue")]
    private let cached = [
        ArchetypeChoice(id: "dragapult-ex", name: "Dragapult", playerCount: 135),
        ArchetypeChoice(id: "crustle-dri", name: "Crustle", playerCount: 40),
        ArchetypeChoice(id: "lost-box", name: "Lost Box", playerCount: 0),
        ArchetypeChoice(id: "mega-rayquaza-ex", name: "Mega Rayquaza", playerCount: 83),
    ]

    private func sections(_ query: String = "", recent: [(id: String, name: String)] = [], showsRecent: Bool = true) -> ArchetypePickerSections {
        ArchetypePickerSections(query: query, custom: custom, cached: cached, recentOpponents: recent, showsRecent: showsRecent)
    }

    @Test func withoutASearchLimitlessShowsOnlyWhatsPlayedMostFirst() {
        #expect(sections().limitless.map(\.id) == ["dragapult-ex", "mega-rayquaza-ex", "crustle-dri"])
        #expect(sections().custom.map(\.name) == ["Alakazam Rogue", "Zekrom Box"])
        #expect(sections().newName == nil)
    }

    @Test func searchingReachesArchetypesNoLongerPlayed() {
        let found = sections("lost")
        #expect(found.limitless.map(\.id) == ["lost-box"])
        #expect(found.custom.isEmpty)
    }

    @Test func searchIgnoresCaseAndAccents() {
        #expect(sections("ZEKROM").custom.map(\.id) == ["custom-1"])
        #expect(sections("dragapúlt").limitless.map(\.id) == ["dragapult-ex"])
    }

    @Test func anUnknownNameCanBeCreatedButAKnownOneCant() {
        #expect(sections("  Gholdengo  ").newName == "Gholdengo")
        #expect(sections("crustle").newName == nil)
        #expect(sections("zekrom box").newName == nil)
    }

    @Test func recentOpponentsAreDistinctNewestFirstWithTheirCount() {
        let recent = sections(recent: [
            ("dragapult-ex", "Dragapult"), ("gone", "Old Rogue"), ("dragapult-ex", "Dragapult"),
            ("custom-1", "Zekrom Box"), ("a", "A"), ("b", "B"), ("c", "C"),
        ]).recent
        #expect(recent.map(\.id) == ["dragapult-ex", "gone", "custom-1", "a", "b"])
        #expect(recent[0].matchCount == 2)
        #expect(recent[0].playerCount == 135, "A known archetype keeps its details")
        #expect(recent[1].name == "Old Rogue", "An unknown one shows the copied name")
    }

    @Test func recentHidesWhileSearchingOrWhenNotAsked() {
        let recent = [(id: "dragapult-ex", name: "Dragapult")]
        #expect(sections("drag", recent: recent).recent.isEmpty)
        #expect(sections(recent: recent, showsRecent: false).recent.isEmpty)
    }
}
