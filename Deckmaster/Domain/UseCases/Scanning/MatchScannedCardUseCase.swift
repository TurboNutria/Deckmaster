/// Turns the lines the camera read into the printing they belong to, if any.
struct MatchScannedCardUseCase {
    struct Reading {
        let clues: PrintedCardClues
        let match: ScanMatch?
    }

    private let matcher: any CardMatching

    init(matcher: any CardMatching) {
        self.matcher = matcher
    }

    func execute(lines: [String]) async throws -> Reading {
        let clues = PrintedCardClues.parse(lines)
        return Reading(clues: clues, match: try await matcher.match(clues))
    }
}
