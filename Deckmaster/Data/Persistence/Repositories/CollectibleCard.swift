import DeckmasterDomain

/// What the collection needs to know about a printing to own copies of it.
nonisolated struct CollectibleCard: Hashable, Sendable {
    var cardID: String
    var setID: String
    var name: String
    /// Nil when the card's details have not been downloaded yet.
    var functionalKey: FunctionalKey?
}
