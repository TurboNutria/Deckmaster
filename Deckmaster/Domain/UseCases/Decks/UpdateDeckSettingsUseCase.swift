import Foundation

struct UpdateDeckSettingsUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    /// An empty name keeps the old one.
    func execute(_ settings: DeckSettings, previousName: String, deckID: UUID) throws {
        var settings = settings
        let trimmed = settings.name.trimmingCharacters(in: .whitespacesAndNewlines)
        settings.name = trimmed.isEmpty ? previousName : trimmed
        try decks.updateSettings(settings, deckID: deckID)
    }
}
