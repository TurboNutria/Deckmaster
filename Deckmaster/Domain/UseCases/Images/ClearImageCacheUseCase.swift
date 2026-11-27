/// Images download again when needed; the collection is not affected.
struct ClearImageCacheUseCase {
    private let images: any ImageCaching

    init(images: any ImageCaching) {
        self.images = images
    }

    func execute() {
        images.removeAll()
    }
}
