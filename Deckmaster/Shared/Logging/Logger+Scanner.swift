import OSLog

extension Logger {
    nonisolated static let subsystem = "dev.byaura.Deckmaster"

    /// Filter by category "Scanner" in Xcode's console to see what the camera reads.
    nonisolated static let scanner = Logger(subsystem: subsystem, category: "Scanner")
}
