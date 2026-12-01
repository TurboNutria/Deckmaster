nonisolated enum BackupError: Error, Equatable {
    /// Not a Deckmaster backup, or damaged.
    case unreadable
    /// Made by a newer version of the app.
    case newerFormat
}
