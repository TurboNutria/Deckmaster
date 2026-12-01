import OSLog

extension Logger {
    /// Filter by category "Shortcuts" in Xcode's console for Siri, Shortcuts and Spotlight.
    nonisolated static let shortcuts = Logger(subsystem: subsystem, category: "Shortcuts")
}
