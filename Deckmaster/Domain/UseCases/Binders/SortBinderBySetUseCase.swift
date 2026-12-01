import Foundation

/// Orders a binder's cards by set release, then collector number.
struct SortBinderBySetUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    func execute(binderID: UUID) throws {
        try binders.sortBySetAndNumber(binderID: binderID)
    }
}
