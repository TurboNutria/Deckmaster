import AppIntents

/// The phrases Siri knows without setup. Shipped phrases are a contract:
/// add new ones, don't rename or remove them. A phrase takes one parameter
/// at most; Siri asks for the rest.
struct DeckmasterShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogMatchIntent(),
            phrases: [
                "Log a \(\.$result) in \(.applicationName)",
                "Log a match with \(\.$deck) in \(.applicationName)",
                "Log a match in \(.applicationName)",
            ],
            shortTitle: "Log Match",
            systemImageName: "plus.circle"
        )
        AppShortcut(
            intent: DeckRecordIntent(),
            phrases: [
                "What's my record with \(\.$deck) in \(.applicationName)",
                "Get my \(.applicationName) record",
            ],
            shortTitle: "Deck Record",
            systemImageName: "chart.bar"
        )
        AppShortcut(
            intent: OpenDeckIntent(),
            phrases: [
                "Open \(\.$target) in \(.applicationName)",
            ],
            shortTitle: "Open Deck",
            systemImageName: "rectangle.stack"
        )
    }
}
