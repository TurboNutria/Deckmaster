import Foundation

/// Renames a binder. A blank name is ignored.
struct RenameBinderUseCase {
    private let binders: any BinderRepository

    init(binders: any BinderRepository) {
        self.binders = binders
    }

    func execute(_ name: String, binderID: UUID) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try binders.renameBinder(binderID, to: trimmed)
    }
}
