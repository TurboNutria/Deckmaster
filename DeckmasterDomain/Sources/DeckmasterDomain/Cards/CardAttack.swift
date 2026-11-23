public struct CardAttack: Codable, Hashable, Sendable {
    public var name: String
    public var cost: [String]
    /// Printed damage, which may carry a modifier: "30", "30+", "50×".
    public var damage: String?
    public var effect: String?

    public init(name: String, cost: [String] = [], damage: String? = nil, effect: String? = nil) {
        self.name = name
        self.cost = cost
        self.damage = damage
        self.effect = effect
    }
}
