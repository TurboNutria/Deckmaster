import Foundation

nonisolated enum DeckFixError: Error, Equatable {
    /// The catalog has no printing of the card to add.
    case cardNotFound
}

/// Adds a suggestion's copies to the deck and makes its cuts. The card is found like an
/// imported line, and saving follows the versioning policy: a version with
/// matches keeps its list and the change starts a new one.
struct ApplyDeckFixUseCase {
    private let resolveDeckList: ResolveDeckListUseCase
    private let saveDeckList: SaveDeckListUseCase

    init(resolveDeckList: ResolveDeckListUseCase, saveDeckList: SaveDeckListUseCase) {
        self.resolveDeckList = resolveDeckList
        self.saveDeckList = saveDeckList
    }

    @discardableResult
    func execute(_ fix: DeckFix, to entries: [DeckEntry], deckID: UUID, format: GameFormat) async throws -> VersionSaveAction {
        let resolved = try await resolveDeckList.execute(DeckList(entries: [fix.line]), format: format)
        guard let entry = resolved.first?.entry else { throw DeckFixError.cardNotFound }
        var draft = DeckListDraft(entries)
        draft.add(entry, copies: fix.copies)
        for cut in fix.cuts {
            draft.cut(cut.count, named: cut.name)
        }
        return try saveDeckList.execute(draft, deckID: deckID)
    }
}
