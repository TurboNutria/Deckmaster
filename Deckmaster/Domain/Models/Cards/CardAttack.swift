nonisolated struct CardAttack: Codable, Hashable, Sendable {
    var name: String
    var cost: [String]
    /// Printed damage, which may carry a modifier: "30", "30+", "50×".
    var damage: String?
    var effect: String?

    init(name: String, cost: [String] = [], damage: String? = nil, effect: String? = nil) {
        self.name = name
        self.cost = cost
        self.damage = damage
        self.effect = effect
    }
}
