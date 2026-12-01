import OSLog

extension Logger {
    /// Filter by category "Advice" in Xcode's console to see what the model returned or why it failed.
    nonisolated static let advice = Logger(subsystem: subsystem, category: "Advice")
}
