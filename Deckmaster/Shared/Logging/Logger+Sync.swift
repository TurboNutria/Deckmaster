import OSLog

extension Logger {
    /// Filter by category "Sync" in Xcode's console to follow iCloud setup.
    nonisolated static let sync = Logger(subsystem: subsystem, category: "Sync")
}
