struct MeasureImageCacheUseCase {
    private let images: any ImageCaching

    init(images: any ImageCaching) {
        self.images = images
    }

    /// Bytes on disk.
    func execute() async -> Int {
        await images.diskUsage()
    }
}
