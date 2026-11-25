import SwiftUI

struct SearchCardRow: View {
    let card: CatalogCard
    let set: CatalogSet?
    let quantity: Int

    @ScaledMetric(relativeTo: .body) private var thumbnailWidth: CGFloat = 44

    var body: some View {
        HStack(spacing: 12) {
            // The ×n badge sits at the end of the row, so the bare image is used here.
            CardImageView(imageBaseURL: card.imageBaseURL)
                .saturation(quantity > 0 ? 1 : 0)
                .opacity(quantity > 0 ? 1 : CardThumbnailView.missingOpacity)
                .frame(width: thumbnailWidth)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(card.name)
                Text(verbatim: "\(set?.ptcglCode ?? set?.name ?? card.setID) \(card.localID)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            if quantity > 0 {
                Text("×\(quantity)")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .accessibilityLabel(Text("Owned \(quantity)"))
            }
        }
    }
}
