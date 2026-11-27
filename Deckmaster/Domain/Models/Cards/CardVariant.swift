/// A printing finish of the same card. Owned copies are counted per variant.
/// Raw values are persisted, so they must never change.
nonisolated enum CardVariant: String, CaseIterable, Codable, Sendable {
    case normal
    case holo
    case reverse
    case firstEdition
    case promo
}

nonisolated extension CardVariant {
    /// The variants a card detail offers: those printed, plus any already
    /// owned. When the data lists none (very new sets), Normal is offered.
    static func displayed(available: [CardVariant], owned: [CardVariant]) -> [CardVariant] {
        let wanted = Set(available).union(owned)
        let result = allCases.filter(wanted.contains)
        return result.isEmpty ? [.normal] : result
    }
}
