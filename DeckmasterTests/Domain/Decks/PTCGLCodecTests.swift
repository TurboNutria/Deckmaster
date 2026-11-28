import Testing
@testable import Deckmaster

struct PTCGLCodecTests {
    /// Top lists from a 445-player Limitless tournament (Nov 2026), written as PTCGL exports them.
    nonisolated static let limitlessLists = [
        "limitless-dragapult-ex",
        "limitless-greninja-ex",
        "limitless-ethan-typhlosion",
        "limitless-toucannon-pbl",
        "limitless-manectric-eelektrik-30c",
    ]

    @Test(arguments: limitlessLists)
    func readsRealListsCompletely(fixture: String) throws {
        let decoded = PTCGLCodec.decode(try Fixture.text(fixture))

        #expect(decoded.unreadableLines.isEmpty)
        #expect(decoded.list.cardCount == 60)
        #expect(decoded.declaredTotal == 60)
        #expect(decoded.list.entries.allSatisfy { $0.reference != nil && $0.section != nil })
    }

    @Test(arguments: limitlessLists)
    func writesExactlyWhatPTCGLExports(fixture: String) throws {
        let text = try Fixture.text(fixture)
        #expect(PTCGLCodec.encode(PTCGLCodec.decode(text).list) == text)
    }

    @Test func readsTheFieldsOfALine() throws {
        let entry = try #require(PTCGLCodec.decode("Pokémon: 4\n4 Dreepy TWM 128").list.entries.first)

        #expect(entry == DeckListEntry(count: 4, name: "Dreepy", reference: PrintingReference(setCode: "TWM", number: "128"), section: .pokemon))
    }

    @Test func keepsSetCodesThatStartWithDigits() throws {
        let entry = try #require(PTCGLCodec.decode("1 Mew ex 30C 66").list.entries.first)
        #expect(entry.reference == PrintingReference(setCode: "30C", number: "66"))
    }

    @Test func readsTheOldPTCGOExport() throws {
        let decoded = PTCGLCodec.decode(try Fixture.text("ptcgo-legacy"))
        let list = decoded.list

        #expect(decoded.unreadableLines.isEmpty)
        #expect(decoded.declaredTotal == 60)
        #expect(list.cardCount == 60)
        #expect(list.entries(in: .pokemon).count == 5)
        #expect(list.entries(in: .trainer).count == 11)
        #expect(list.entries(in: .energy).map(\.name) == ["Double Colorless Energy", "Unit Energy GRW"])
        #expect(list.entries(in: .energy).last?.reference == PrintingReference(setCode: "UPR", number: "137"))
        #expect(list.entries.contains { $0.name == "Ditto Prism Star" })
    }

    @Test func readsBasicEnergyWrittenWithSymbols() throws {
        let energy = PTCGLCodec.decode(try Fixture.text("ptcgl-symbols")).list.entries(in: .energy)

        #expect(energy == [
            DeckListEntry(count: 5, name: "Basic {R} Energy", reference: PrintingReference(setCode: "Energy", number: "2"), section: .energy),
            DeckListEntry(count: 4, name: "Basic {D} Energy", reference: PrintingReference(setCode: "SVE", number: "7"), section: .energy),
        ])
        #expect(NameNormalizer.normalize(energy[0].name) == NameNormalizer.normalize("Fire Energy"))
    }

    @Test func readsAHandWrittenListAndReportsTheRest() throws {
        let decoded = PTCGLCodec.decode(try Fixture.text("messy-paste"))
        let list = decoded.list

        #expect(decoded.unreadableLines == [
            .init(lineNumber: 1, text: "My Gardevoir list for Saturday!"),
            .init(lineNumber: 10, text: "this line is not a card"),
        ])
        #expect(decoded.declaredTotal == 14)
        #expect(list.cardCount == 14)
        #expect(list.entries.map(\.name) == ["Ralts", "Kirlia", "Iono", "Professor's Research", "Artazon"])
        #expect(list.entries[0].count == 4)
        #expect(list.entries[2].reference == nil)
        #expect(list.entries[2].section == .pokemon, "Kept where it was listed; the catalog corrects it")
        #expect(list.entries[3].section == .trainer)
        #expect(list.entries[4].reference == PrintingReference(setCode: "PAL", number: "171"))
    }

    @Test(arguments: ["0 Iono PAL 185", "123 Iono PAL 185", "4", "Iono PAL 185", "-"])
    func rejectsLinesThatAreNotCards(line: String) {
        let decoded = PTCGLCodec.decode(line)
        #expect(decoded.list.entries.isEmpty)
        #expect(decoded.unreadableLines.count == 1)
    }

    @Test func aCardNameIsNotAHeader() {
        let decoded = PTCGLCodec.decode("Energy: 1\nPsychic Energy\n1 Psychic Energy MEE 13")

        #expect(decoded.unreadableLines.map(\.text) == ["Psychic Energy"])
        #expect(decoded.list.entries.first?.section == .energy)
    }

    @Test func readsWindowsLineEndings() {
        let decoded = PTCGLCodec.decode("Trainer: 4\r\n4 Iono PAL 185\r\n")
        #expect(decoded.list.entries.first?.section == .trainer)
        #expect(decoded.list.cardCount == 4)
    }

    @Test func writesNumbersWithoutPadding() {
        let list = DeckList(entries: [
            DeckListEntry(count: 4, name: "Sprigatito", reference: PrintingReference(setCode: "SVI", number: "013"), section: .pokemon),
            DeckListEntry(count: 1, name: "Lost City", reference: PrintingReference(setCode: "LOR", number: "TG01"), section: .trainer),
        ])

        #expect(PTCGLCodec.encode(list) == """
        Pokémon: 4
        4 Sprigatito SVI 13

        Trainer: 1
        1 Lost City LOR TG01

        Total Cards: 5

        """)
    }

    @Test func writesBasicEnergyAsPTCGLDoes() {
        let list = DeckList(entries: [
            DeckListEntry(count: 3, name: "Basic Psychic Energy", reference: PrintingReference(setCode: "MEE", number: "013"), section: .energy),
            DeckListEntry(count: 1, name: "Basic Energy Retrieval", reference: nil, section: .energy),
        ])
        #expect(PTCGLCodec.encode(list) == "Energy: 4\n3 Psychic Energy MEE 13\n1 Basic Energy Retrieval\n\nTotal Cards: 4\n")
    }

    @Test func writesUnsortedLinesAfterTheSections() {
        let list = DeckList(entries: [
            DeckListEntry(count: 4, name: "Iono", reference: nil, section: nil),
            DeckListEntry(count: 2, name: "Ralts", reference: PrintingReference(setCode: "SVI", number: "84"), section: .pokemon),
        ])

        #expect(PTCGLCodec.encode(list) == "Pokémon: 2\n2 Ralts SVI 84\n\n4 Iono\n\nTotal Cards: 6\n")
    }
}
