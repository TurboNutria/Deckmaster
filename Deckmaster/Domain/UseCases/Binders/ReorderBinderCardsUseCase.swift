import Foundation

/// The order of the cards in a binder, after dragging one.
struct ReorderBinderCardsUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    func execute(_ cardIDs: [String], binderID: UUID) throws {
        try binders.reorderCards(cardIDs, inBinder: binderID)
    }
}
