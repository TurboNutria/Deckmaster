nonisolated struct CardAbility: Codable, Hashable, Sendable {
    static let defaultKind = "Ability"

    var name: String
    /// "Ability", or older kinds such as "Poké-Power" and "Poké-Body".
    var kind: String
    var effect: String

    init(name: String, kind: String = Self.defaultKind, effect: String = "") {
        self.name = name
        self.kind = kind
        self.effect = effect
    }
}
