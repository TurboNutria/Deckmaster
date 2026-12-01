import Foundation

/// Adds cards at the end of a binder, once each.
struct AddCardsToBinderUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    func execute(_ cards: [CollectibleCard], binderID: UUID) throws {
        try binders.add(cards, toBinder: binderID)
    }
}
