import AppIntents

/// Opens a deck's page; also what a deck found in Spotlight opens.
struct OpenDeckIntent: OpenIntent {
    static let title: LocalizedStringResource = "Open Deck"
    static let description = IntentDescription("Opens a deck in Prize Card.")

    @Parameter(title: "Deck")
    var target: DeckEntity

    @Dependency private var navigation: NavigationModel

    @MainActor
    func perform() async throws -> some IntentResult {
        navigation.show(.deck(id: target.id))
        return .result()
    }
}
