import Foundation

/// A new, empty binder after the others.
struct CreateBinderUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    @discardableResult
    func execute(name: String) throws -> UUID {
        try binders.createBinder(name: name.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
