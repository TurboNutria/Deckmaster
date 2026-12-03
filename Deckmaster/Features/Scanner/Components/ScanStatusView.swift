// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI

/// A hint over the camera while no card is recognised.
struct ScanStatusView: View {
    private enum Constants {
        static let horizontalPadding: CGFloat = 14
        static let verticalPadding: CGFloat = 8
    }

    let status: ScannerViewModel.Status

    var body: some View {
        if let text {
            Text(text)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, Constants.horizontalPadding)
                .padding(.vertical, Constants.verticalPadding)
                .background(.regularMaterial, in: .capsule)
        }
    }

    private var text: LocalizedStringResource? {
        switch status {
        case .lookingForCard: .scannerLookingForCardLabel
        case .readingCard: .scannerReadingCardLabel
        case .matched: nil
        }
    }
}
#endif
