/// The three sections of a PTCGL decklist, in the order they are exported.
/// Raw values are persisted, so they must never change.
nonisolated enum CardCategory: String, CaseIterable, Codable, Sendable {
    case pokemon
    case trainer
    case energy
}
