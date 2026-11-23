/// A printing finish of the same card. Owned copies are counted per variant.
/// Raw values are persisted, so they must never change.
public enum CardVariant: String, CaseIterable, Codable, Sendable {
    case normal
    case holo
    case reverse
    case firstEdition
    case promo
}
