import SwiftUI

/// The card's art, blurred, behind a card page's header.
struct CardArtBackdropView: View {
    private enum Constants {
        static let appearDuration = 0.3
    }

    let imageBaseURL: URL?
    let theme: CardTheme
    let headerGeometry: HeaderGeometry

    @Environment(\.dependencies) private var dependencies
    @State private var backdrop: PlatformImage?

    var body: some View {
        HeaderBackdropView(backdrop: backdrop, theme: theme, headerGeometry: headerGeometry)
            .task(id: imageBaseURL) {
                guard let imageBaseURL else {
                    backdrop = nil
                    return
                }
                let loadCardImage = LoadCardImageUseCase(images: dependencies.images)
                let image: PlatformImage? = if let cached = loadCardImage.cached(baseURL: imageBaseURL, quality: .low) {
                    cached
                } else {
                    try? await loadCardImage.execute(baseURL: imageBaseURL, quality: .low)
                }
                guard let image, let blurred = await CardBackdrop.make(from: image) else { return }
                withAnimation(.easeOut(duration: Constants.appearDuration)) {
                    backdrop = blurred
                }
            }
    }
}
