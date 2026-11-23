/// Raw values are persisted, so they must never change.
public enum GameFormat: String, CaseIterable, Codable, Sendable {
    case standard
    case expanded
}
