import DeckmasterDomain

nonisolated protocol CardMatching: Sendable {
    func match(_ clues: PrintedCardClues) async throws -> ScanMatch?
}
