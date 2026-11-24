/// Screens pushed on top of a sidebar selection.
enum Route: Hashable, Codable {
    case set(id: String)
    case card(id: String)
}
