import SwiftUI

struct FeatureButton: View {
    private enum Constants {
        static let featuredSymbol = "star.fill"
        static let notFeaturedSymbol = "star"
    }

    let isFeatured: Bool
    let isEnabled: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        Button {
            onChange(!isFeatured)
        } label: {
            if isFeatured {
                Label(.cardDetailUnfeatureButton, systemImage: Constants.featuredSymbol)
            } else {
                Label(.cardDetailFeatureButton, systemImage: Constants.notFeaturedSymbol)
            }
        }
        .disabled(!isEnabled)
    }
}
