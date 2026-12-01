import Foundation

/// The order binders are listed in, in the sidebar and the collection.
struct ReorderBindersUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    func execute(_ binderIDs: [UUID]) throws {
        try binders.reorderBinders(binderIDs)
    }
}
