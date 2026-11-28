import SwiftUI

/// The card's high-resolution art filling the screen, to pinch and pan.
struct CardImageViewer: View {
    private enum Constants {
        /// A card's corners are rounded about 3 mm on its 63 mm width.
        static let cornerRatio: CGFloat = 3 / 63
    }

    let cardName: String
    let imageBaseURL: URL?

    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss
    @State private var image: UIImage?

    var body: some View {
        NavigationStack {
            Group {
                if let image {
                    ZoomableImageView(image: image, cornerRatio: Constants.cornerRatio)
                        .ignoresSafeArea()
                        .accessibilityLabel(Text(cardName))
                        .accessibilityAddTraits(.isImage)
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.themeBackground)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
            }
        }
        .task(id: imageBaseURL) {
            guard let imageBaseURL else { return }
            let loadCardImage = LoadCardImageUseCase(images: dependencies.images)
            image = loadCardImage.cached(baseURL: imageBaseURL, quality: .high)
            guard image == nil else { return }
            image = try? await loadCardImage.execute(baseURL: imageBaseURL, quality: .high)
        }
    }
}
