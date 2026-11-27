/// Raw values are persisted, so they must never change.
nonisolated enum GameFormat: String, CaseIterable, Codable, Sendable {
    case standard
    case expanded
}
