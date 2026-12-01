/// Opponent archetypes for Siri's and Shortcuts' pickers.
struct FindArchetypesUseCase {
    private let shortcuts: any ShortcutsReading

    init(shortcuts: any ShortcutsReading) {
        self.shortcuts = shortcuts
    }

    func execute(ids: [String]) throws -> [ArchetypeChoice] {
        try shortcuts.archetypes(ids: ids)
    }

    func execute(matching query: String?, limit: Int) throws -> [ArchetypeChoice] {
        try shortcuts.archetypes(matching: query, limit: limit)
    }
}
