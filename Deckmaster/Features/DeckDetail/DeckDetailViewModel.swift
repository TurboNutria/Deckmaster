import Foundation
import Observation

/// The deck page reads the deck with `@Query`. This downloads the card
/// details its rules need and saves the changes made from the page.
@Observable
final class DeckDetailViewModel {
    let deckID: UUID
    private(set) var actionError: LocalizedStringResource?

    private let loadCardDetails: LoadCardDetailsUseCase
    private let saveDeckList: SaveDeckListUseCase
    private let updateDeckSettings: UpdateDeckSettingsUseCase
    private let createArchetype: CreateArchetypeUseCase
    private let setDeckArchived: SetDeckArchivedUseCase
    private let deleteDeck: DeleteDeckUseCase

    init(
        deckID: UUID,
        loadCardDetails: LoadCardDetailsUseCase,
        saveDeckList: SaveDeckListUseCase,
        updateDeckSettings: UpdateDeckSettingsUseCase,
        createArchetype: CreateArchetypeUseCase,
        setDeckArchived: SetDeckArchivedUseCase,
        deleteDeck: DeleteDeckUseCase
    ) {
        self.deckID = deckID
        self.loadCardDetails = loadCardDetails
        self.saveDeckList = saveDeckList
        self.updateDeckSettings = updateDeckSettings
        self.createArchetype = createArchetype
        self.setDeckArchived = setDeckArchived
        self.deleteDeck = deleteDeck
    }

    convenience init(deckID: UUID, dependencies: AppDependencies) {
        self.init(
            deckID: deckID,
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails),
            saveDeckList: SaveDeckListUseCase(decks: dependencies.decks),
            updateDeckSettings: UpdateDeckSettingsUseCase(decks: dependencies.decks),
            createArchetype: CreateArchetypeUseCase(decks: dependencies.decks),
            setDeckArchived: SetDeckArchivedUseCase(decks: dependencies.decks),
            deleteDeck: DeleteDeckUseCase(decks: dependencies.decks)
        )
    }

    /// Best effort: offline, the page shows what it has and says which rules
    /// it couldn't check. The loader skips details that are still fresh.
    func loadDetails(for cardIDs: [String]) async {
        guard !cardIDs.isEmpty else { return }
        try? await loadCardDetails.execute(cardIDs: cardIDs)
    }

    func remove(_ cardID: String, from entries: [DeckEntry]) {
        var draft = DeckListDraft(entries)
        draft.remove(cardID)
        save(draft)
    }

    /// For another printing or another card: it keeps the copies.
    func replace(_ cardID: String, with picked: PickedCard, in entries: [DeckEntry]) {
        var draft = DeckListDraft(entries)
        draft.replace(cardID, with: picked.entry)
        save(draft, replacements: [cardID: picked.entry.cardID])
    }

    func setArchived(_ isArchived: Bool) {
        perform { try setDeckArchived.execute(isArchived, deckID: deckID) }
    }

    /// False when deleting failed; the error is shown on the page.
    func delete() -> Bool {
        perform { try deleteDeck.execute(deckID: deckID) }
    }

    func makeEditList(entries: [DeckEntry], format: GameFormat, hasMatches: Bool) -> EditDeckListViewModel {
        EditDeckListViewModel(deckID: deckID, entries: entries, format: format, hasMatches: hasMatches, saveDeckList: saveDeckList)
    }

    func makeSettings(_ settings: DeckSettings, cardIDs: [String]) -> DeckSettingsViewModel {
        DeckSettingsViewModel(
            deckID: deckID,
            settings: settings,
            cardIDs: cardIDs,
            updateDeckSettings: updateDeckSettings,
            createArchetype: createArchetype
        )
    }

    private func save(_ draft: DeckListDraft, replacements: [String: String] = [:]) {
        perform { try saveDeckList.execute(draft, deckID: deckID, replacements: replacements) }
    }

    @discardableResult
    private func perform(_ action: () throws -> Void) -> Bool {
        do {
            try action()
            actionError = nil
            return true
        } catch {
            actionError = userMessage(for: error)
            return false
        }
    }
}
