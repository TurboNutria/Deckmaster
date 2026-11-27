/// Adds copies to what is already owned. A negative count takes them away.
struct AddCardCopiesUseCase {
    private let collection: any CollectionRepository

    init(collection: any CollectionRepository) {
        self.collection = collection
    }

    func execute(_ count: Int, of card: CollectibleCard, variant: CardVariant) throws {
        try collection.add(count, of: card, variant: variant)
    }
}
