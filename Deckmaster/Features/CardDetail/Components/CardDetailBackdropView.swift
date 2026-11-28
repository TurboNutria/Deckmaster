import SwiftUI

/// The card's art, blurred, from behind the navigation bar down to the end of
/// the header, fading into the page. It follows the header as the list scrolls
/// and stretches when pulled down.
struct CardDetailBackdropView: View {
    private enum Constants {
        /// How far past the header the fade reaches, and how far above it it starts.
        static let fadeLength: CGFloat = 64
        static let fadeSpan: CGFloat = 2
        /// Keeps the title and subtitle readable on bright art.
        static let scrimOpacity = 0.2
        static let appearDuration = 0.3
    }

    let imageBaseURL: URL?
    let theme: CardTheme
    let headerGeometry: CardHeaderGeometry

    @Environment(\.dependencies) private var dependencies
    @State private var backdrop: UIImage?
    @State private var top: CGFloat = .zero

    var body: some View {
        ZStack(alignment: .top) {
            theme.background
            if let backdrop, let bottom = headerGeometry.bottom {
                let height = max(bottom - top + Constants.fadeLength, .zero)
                Color.clear
                    .frame(height: height)
                    .overlay {
                        Image(uiImage: backdrop)
                            .resizable()
                            .scaledToFill()
                    }
                    .overlay(theme.background.opacity(Constants.scrimOpacity))
                    .clipped()
                    .mask { fade(height: height) }
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { top = $0 }
        .accessibilityHidden(true)
        .task(id: imageBaseURL) {
            guard let imageBaseURL else {
                backdrop = nil
                return
            }
            let loadCardImage = LoadCardImageUseCase(images: dependencies.images)
            let image: UIImage? = if let cached = loadCardImage.cached(baseURL: imageBaseURL, quality: .low) {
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

    private func fade(height: CGFloat) -> some View {
        let solidUntil = height > .zero ? max(.zero, (height - Constants.fadeLength * Constants.fadeSpan) / height) : .zero
        return LinearGradient(
            stops: [
                .init(color: .black, location: .zero),
                .init(color: .black, location: solidUntil),
                .init(color: .clear, location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
