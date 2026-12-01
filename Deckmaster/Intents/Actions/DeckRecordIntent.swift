import AppIntents

/// "What's my record with Zekrom?", out loud. Testing matches don't count,
/// as on the deck page.
struct DeckRecordIntent: AppIntent {
    static let title: LocalizedStringResource = "Get Deck Record"
    static let description = IntentDescription("Tells the wins, losses and ties of a deck.")
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "Deck")
    var deck: DeckEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Get the record of \(\.$deck)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        let record = deck.record
        return .result(value: record, dialog: "\(deck.name) is \(record).")
    }
}
