import SwiftUI

/// Under the card index: until it's downloaded, why Start and the card
/// avatar wait, then what the catalog covers.
struct CatalogIndexFooter: View {
    private enum Constants {
        static let spacing: CGFloat = 4
    }

    let isReady: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            if !isReady {
                Text(.onboardingCardIndexWaitFooter)
            }
            Text(.onboardingCardIndexFooter)
        }
    }
}
