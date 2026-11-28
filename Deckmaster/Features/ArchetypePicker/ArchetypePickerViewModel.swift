import Foundation
import Observation

/// Creates an archetype from the search text, and tells how fresh the Limitless list is.
@Observable
final class ArchetypePickerViewModel {
    private(set) var createError: LocalizedStringResource?

    private let createArchetype: CreateArchetypeUseCase
    private let refreshArchetypes: RefreshArchetypesUseCase

    init(createArchetype: CreateArchetypeUseCase, refreshArchetypes: RefreshArchetypesUseCase) {
        self.createArchetype = createArchetype
        self.refreshArchetypes = refreshArchetypes
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            createArchetype: CreateArchetypeUseCase(decks: dependencies.decks),
            refreshArchetypes: RefreshArchetypesUseCase(updater: dependencies.archetypeUpdater)
        )
    }

    var limitlessLastUpdated: Date? { refreshArchetypes.lastUpdated }

    /// Nil when it couldn't be saved; the error shows in the list.
    func create(named name: String, iconCardID: String?) -> ArchetypeChoice? {
        do {
            guard let id = try createArchetype.execute(name: name, iconCardID: iconCardID) else { return nil }
            createError = nil
            return ArchetypeChoice(id: id, name: name.trimmingCharacters(in: .whitespacesAndNewlines), iconCardID: iconCardID)
        } catch {
            createError = userMessage(for: error)
            return nil
        }
    }
}
