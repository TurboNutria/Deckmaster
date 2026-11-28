nonisolated protocol ArchetypeIndexing: Sendable {
    /// Refreshes the cached archetypes from recent Limitless standings.
    func indexArchetypes() async throws
}
