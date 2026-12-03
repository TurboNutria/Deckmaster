import SwiftUI

/// A blurred image from behind the navigation bar down to the end of the
/// header, fading into the themed page. It follows the header as the page
/// scrolls and stretches when pulled down. Plain themed background until the
/// image is ready.
struct HeaderBackdropView: View {
    private enum Constants {
        /// How far past the header the fade reaches, and how far above it it starts.
        static let fadeLength: CGFloat = 64
        static let fadeSpan: CGFloat = 2
        /// Keeps the title and subtitle readable on bright art.
        static let scrimOpacity = 0.2
    }

    let backdrop: PlatformImage?
    let theme: CardTheme
    let headerGeometry: HeaderGeometry

    @State private var top: CGFloat = .zero

    var body: some View {
        ZStack(alignment: .top) {
            theme.background
            if let backdrop, let bottom = headerGeometry.bottom {
                let height = max(bottom - top + Constants.fadeLength, .zero)
                Color.clear
                    .frame(height: height)
                    .overlay {
                        Image(platformImage: backdrop)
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
