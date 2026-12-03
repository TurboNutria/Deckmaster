import SwiftUI

/// A binder's cover cards, laid out as on the cover and blurred, behind a
/// binder page's header.
struct BinderCoverBackdropView: View {
    private enum Constants {
        static let appearDuration = 0.3
    }

    /// In cover order.
    let imageBaseURLs: [URL]
    let theme: CardTheme
    let headerGeometry: HeaderGeometry

    @Environment(\.dependencies) private var dependencies
    @State private var backdrop: PlatformImage?

    var body: some View {
        HeaderBackdropView(backdrop: backdrop, theme: theme, headerGeometry: headerGeometry)
            .task(id: imageBaseURLs) {
                let loadCardImage = LoadCardImageUseCase(images: dependencies.images)
                var images: [PlatformImage] = []
                for url in imageBaseURLs {
                    let image: PlatformImage? = if let cached = loadCardImage.cached(baseURL: url, quality: .low) {
                        cached
                    } else {
                        try? await loadCardImage.execute(baseURL: url, quality: .low)
                    }
                    if let image { images.append(image) }
                }
                guard !Task.isCancelled else { return }
                let blurred = await CardBackdrop.makeCover(from: images)
                withAnimation(.easeOut(duration: Constants.appearDuration)) {
                    backdrop = blurred
                }
            }
    }
}
