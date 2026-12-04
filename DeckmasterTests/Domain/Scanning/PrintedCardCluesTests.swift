import Testing
@testable import Deckmaster

struct PrintedCardCluesTests {
    @Test func readsTheModernStrip() {
        let clues = PrintedCardClues.parse(["Masquerain", "HP 110", "J DLR EN 003/103", "Illus. Kazumasa Yasukuni"])

        #expect(clues.setCode == "DLR")
        #expect(clues.number == CardNumber("3"))
        #expect(clues.officialCount == 103)
        #expect(clues.regulationMark == "J")
        #expect(clues.normalizedLines.first == "masquerain")
    }

    @Test(arguments: ["DLREN 003 / 103", "DLR EN O03/1O3"])
    func toleratesOCRNoise(line: String) {
        let clues = PrintedCardClues.parse([line])
        #expect(clues.setCode == "DLR")
        #expect(clues.number == CardNumber("3"))
        #expect(clues.officialCount == 103)
    }

    @Test(arguments: ["G SVI ES 003/198", "G SVI FR 003/198", "G SVI DE 003/198", "G SVI IT 003/198", "G SVI PT 003/198", "G SVIES 003/198"])
    func readsStripsInEveryPrintedLanguage(line: String) {
        let clues = PrintedCardClues.parse(["Pikachu", line])
        #expect(clues.setCode == "SVI")
        #expect(clues.regulationMark == "G")
        #expect(clues.number == CardNumber("3"))
        #expect(clues.officialCount == 198)
    }

    @Test func rulesTextIsNotACode() {
        let clues = PrintedCardClues.parse(["Roba 2 cartas por en tu turno", "G SVI ES", "003/198"])
        #expect(clues.setCodes == ["SVI"])
    }

    @Test func theCodeBesideTheNumberComesFirst() {
        let clues = PrintedCardClues.parse(["PAR ES", "G SVI ES 003/198"])
        #expect(clues.setCodes == ["SVI", "PAR"])
    }

    @Test func readsNumberAloneOnOlderCards() {
        let clues = PrintedCardClues.parse(["Boss's Orders", "189/202"])

        #expect(clues.setCode == nil)
        #expect(clues.number == CardNumber("189"))
        #expect(clues.officialCount == 202)
    }

    @Test func keepsLetterPrefixes() {
        let clues = PrintedCardClues.parse(["LOR EN TG01/TG30"])
        #expect(clues.number?.key == "TG1")
        #expect(clues.officialCount == 30)
    }

    @Test func attackDamageIsNotANumber() {
        let clues = PrintedCardClues.parse(["Bug Out 50×", "Weakness ×2", "HP 110"])
        #expect(clues.number == nil)
        #expect(clues.setCode == nil)
    }

    @Test func nothingReadIsEmpty() {
        #expect(PrintedCardClues.parse([]).isEmpty)
    }
}
