import Foundation
import Observation

/// Name, format, archetype and artwork. Done saves them together.
@Observable
final class DeckSettingsViewModel {
    var settings: DeckSettings
    /// The deck's cards, to choose the hero and background from.
    let cardIDs: [String]
    private(set) var saveError: LocalizedStringResource?

    private let deckID: UUID
    private let previousName: String
    private let updateDeckSettings: UpdateDeckSettingsUseCase
    private let createArchetype: CreateArchetypeUseCase

    init(
        deckID: UUID,
        settings: DeckSettings,
        cardIDs: [String],
        updateDeckSettings: UpdateDeckSettingsUseCase,
        createArchetype: CreateArchetypeUseCase
    ) {
        self.deckID = deckID
        self.settings = settings
        self.previousName = settings.name
        self.cardIDs = cardIDs
        self.updateDeckSettings = updateDeckSettings
        self.createArchetype = createArchetype
    }

    /// The new archetype is chosen for the deck straight away.
    func addArchetype(named name: String) {
        do {
            if let id = try createArchetype.execute(name: name, iconCardID: settings.heroCardID) {
                settings.archetypeID = id
            }
            saveError = nil
        } catch {
            saveError = userMessage(for: error)
        }
    }

    /// False when saving failed; the error is shown and the sheet stays.
    func save() -> Bool {
        do {
            try updateDeckSettings.execute(settings, previousName: previousName, deckID: deckID)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
