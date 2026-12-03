nonisolated enum BackupError: Error, Equatable {
    /// Not a Prize Card backup, or damaged.
    case unreadable
    /// Made by a newer version of the app.
    case newerFormat
}
