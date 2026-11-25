import DeckmasterDomain

/// Writes to the collection. Screens read it with `@Query`.
protocol CollectionRepository {
    /// Adds copies to whatever is already owned of that printing and variant.
    func add(_ count: Int, of card: CollectibleCard, variant: CardVariant) throws
    /// Sets the owned copies. Zero or less removes the card from the collection.
    func setQuantity(_ quantity: Int, of card: CollectibleCard, variant: CardVariant) throws
    /// Featured cards are shown at the top of the collection. Only owned cards can be featured.
    func setFeatured(_ isFeatured: Bool, cardID: String) throws
    /// Folds rows that iCloud duplicated into one per printing and variant.
    func mergeDuplicates() throws
}
