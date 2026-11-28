import Foundation
import Observation

/// Edits a copy of the list; Done saves it, Cancel drops it.
@Observable
final class EditDeckListViewModel {
    private enum Constants {
        static let maxCopies = 60
    }

    let format: GameFormat
    /// Changing cards on a played version keeps it and saves a new one.
    let hasMatches: Bool
    private(set) var draft: DeckListDraft
    private(set) var saveError: LocalizedStringResource?

    private let deckID: UUID
    private let original: DeckListDraft
    private let saveDeckList: SaveDeckListUseCase

    init(deckID: UUID, entries: [DeckEntry], format: GameFormat, hasMatches: Bool, saveDeckList: SaveDeckListUseCase) {
        self.deckID = deckID
        self.format = format
        self.hasMatches = hasMatches
        self.draft = DeckListDraft(entries)
        self.original = DeckListDraft(entries)
        self.saveDeckList = saveDeckList
    }

    var maxCopies: Int {
        Constants.maxCopies
    }

    var hasChanges: Bool {
        draft != original
    }

    var validation: DeckValidation {
        DeckValidator.validate(draft.entries, format: format)
    }

    /// Pokémon, Trainer, Energy, then cards whose category is unknown.
    var sections: [(category: CardCategory?, entries: [DeckEntry])] {
        let order: [CardCategory?] = CardCategory.allCases + [nil]
        return order.compactMap { category in
            let entries = draft.entries.filter { $0.category == category }
            return entries.isEmpty ? nil : (category, entries)
        }
    }

    func setCount(_ count: Int, of cardID: String) {
        draft.setCount(min(count, Constants.maxCopies), of: cardID)
    }

    func remove(_ cardID: String) {
        draft.remove(cardID)
    }

    func add(_ picked: PickedCard) {
        draft.add(picked.entry)
    }

    /// False when saving failed; the error is shown and the sheet stays.
    func save() -> Bool {
        guard hasChanges else { return true }
        do {
            try saveDeckList.execute(draft, deckID: deckID)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
