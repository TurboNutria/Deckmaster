import SwiftUI

/// A hint over the camera while no card is recognised.
struct ScanStatusView: View {
    let status: ScannerViewModel.Status

    var body: some View {
        if let text {
            Text(text)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.regularMaterial, in: .capsule)
        }
    }

    private var text: LocalizedStringResource? {
        switch status {
        case .lookingForCard: "Point the camera at the bottom of a card"
        case .readingCard: "Reading the card number…"
        case .matched: nil
        }
    }
}
