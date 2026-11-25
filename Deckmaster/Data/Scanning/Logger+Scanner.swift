import OSLog

extension Logger {
    /// Filter by category "Scanner" in Xcode's console to see what the camera reads.
    nonisolated static let scanner = Logger(subsystem: "dev.byaura.Deckmaster", category: "Scanner")
}
