import Foundation

/// Up to four cards of the binder on its cover; none uses the first cards.
struct SetBinderCoverUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    func execute(_ cardIDs: [String], binderID: UUID) throws {
        try binders.setCover(cardIDs, binderID: binderID)
    }
}
