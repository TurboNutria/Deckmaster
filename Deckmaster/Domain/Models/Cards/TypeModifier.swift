/// A weakness or resistance: an energy type and its printed value ("×2", "-30").
nonisolated struct TypeModifier: Codable, Hashable, Sendable {
    var type: String
    var value: String

    init(type: String, value: String) {
        self.type = type
        self.value = value
    }
}
