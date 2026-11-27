import Foundation

/// Shrinks a library photo to the stored avatar size. Nil when the data is not an image.
struct PrepareAvatarPhotoUseCase {
    func execute(_ data: Data) async -> Data? {
        await AvatarPhoto.prepare(data)
    }
}
