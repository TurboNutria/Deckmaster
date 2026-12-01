import Foundation

/// Takes a card out of a binder, and off its cover.
struct RemoveCardFromBinderUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    func execute(cardID: String, binderID: UUID) throws {
        try binders.remove(cardID: cardID, fromBinder: binderID)
    }
}
