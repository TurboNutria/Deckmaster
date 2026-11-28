/// The rules a deck breaks, and which cards get a legality badge.
nonisolated struct DeckValidation: Hashable, Sendable {
    let issues: [DeckIssue]
    let notLegalCardIDs: Set<String>
    /// The card data has no verdict yet; shown apart, not as a broken rule.
    let unconfirmedCardIDs: Set<String>
    /// Some cards have no details yet, so trait-based rules may be incomplete.
    let hasCardsWithoutDetails: Bool

    var isValid: Bool {
        issues.isEmpty
    }
}
