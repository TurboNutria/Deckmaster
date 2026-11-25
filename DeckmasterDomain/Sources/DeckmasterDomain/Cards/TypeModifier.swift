/// A weakness or resistance: an energy type and its printed value ("×2", "-30").
public struct TypeModifier: Codable, Hashable, Sendable {
    public var type: String
    public var value: String

    public init(type: String, value: String) {
        self.type = type
        self.value = value
    }
}
