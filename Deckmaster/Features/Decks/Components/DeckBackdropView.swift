import SwiftUI

/// A card's art blurred into a wash behind a deck's name, under a scrim that
/// keeps the text readable. Plain surface colour until the art loads.
struct DeckBackdropView: View {
    private enum Constants {
        static let scrimOpacity = 0.55
        static let appearDuration = 0.3
    }

    let imageBaseURL: URL?

    @Environment(\.dependencies) private var dependencies
    @State private var backdrop: PlatformImage?

    var body: some View {
        ZStack {
            Rectangle().fill(.themeSurface)
            if let backdrop {
                Image(platformImage: backdrop)
                    .resizable()
                    .scaledToFill()
                    .overlay(ThemeColor.themeSurface.opacity(Constants.scrimOpacity))
                    .transition(.opacity)
            }
        }
        .accessibilityHidden(true)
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
