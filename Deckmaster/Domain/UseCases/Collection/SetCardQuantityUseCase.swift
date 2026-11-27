/// Sets how many copies are owned. Zero removes the card from the collection.
struct SetCardQuantityUseCase {
    private let collection: any CollectionRepository

    init(collection: any CollectionRepository) {
        self.collection = collection
    }

    func execute(_ quantity: Int, of card: CollectibleCard, variant: CardVariant) throws {
        try collection.setQuantity(quantity, of: card, variant: variant)
    }
}
