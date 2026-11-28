/// What saving an edited list does to the deck's versions.
nonisolated enum VersionSaveAction: Hashable, Sendable {
    case nothingChanged
    /// The edit replaces the current version's list.
    case updateCurrentVersion
    /// The current version keeps its list, and its matches, and a new one starts.
    case createVersion(number: Int)
}
