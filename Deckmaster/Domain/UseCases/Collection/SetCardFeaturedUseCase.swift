/// Featured cards are shown at the top of the collection.
struct SetCardFeaturedUseCase {
    private let collection: any CollectionRepository

    init(collection: any CollectionRepository) {
        self.collection = collection
    }

    func execute(_ isFeatured: Bool, cardID: String) throws {
        try collection.setFeatured(isFeatured, cardID: cardID)
    }
}
