import Foundation

/// Deletes a binder. The cards stay in the collection.
struct DeleteBinderUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    func execute(binderID: UUID) throws {
        try binders.deleteBinder(binderID)
    }
}
