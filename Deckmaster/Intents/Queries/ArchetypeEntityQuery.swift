import AppIntents

/// Archetypes by id and by name; suggestions start with recent opponents.
struct ArchetypeEntityQuery: EntityStringQuery {
    private enum Constants {
        static let limit = 20
    }

    @Dependency private var dependencies: AppDependencies

    @MainActor
    func entities(for identifiers: [String]) async throws -> [ArchetypeEntity] {
        try findArchetypes.execute(ids: identifiers).map(ArchetypeEntity.init)
    }

    @MainActor
    func entities(matching string: String) async throws -> [ArchetypeEntity] {
        try findArchetypes.execute(matching: string, limit: Constants.limit).map(ArchetypeEntity.init)
    }

    @MainActor
    func suggestedEntities() async throws -> [ArchetypeEntity] {
        try findArchetypes.execute(matching: nil, limit: Constants.limit).map(ArchetypeEntity.init)
    }

    @MainActor
    private var findArchetypes: FindArchetypesUseCase {
        FindArchetypesUseCase(shortcuts: dependencies.shortcuts)
    }
}
