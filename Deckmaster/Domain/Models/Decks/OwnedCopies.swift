/// Copies of one printing in the collection, as the missing-card count needs them.
/// Several values for the same card are added together.
nonisolated struct OwnedCopies: Hashable, Sendable {
    let cardID: String
    /// Nil when the card was added before its details were downloaded.
    let functionalKey: FunctionalKey?
    let quantity: Int
}
