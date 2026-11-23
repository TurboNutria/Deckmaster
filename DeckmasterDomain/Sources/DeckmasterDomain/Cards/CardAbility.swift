public struct CardAbility: Codable, Hashable, Sendable {
    public var name: String
    /// "Ability", or older kinds such as "Poké-Power" and "Poké-Body".
    public var kind: String
    public var effect: String

    public init(name: String, kind: String = "Ability", effect: String = "") {
        self.name = name
        self.kind = kind
        self.effect = effect
    }
}
