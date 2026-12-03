// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI

struct ScanTrayView: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let cornerRadius: CGFloat = 24
        static let bottomPadding: CGFloat = 8
    }

    @Bindable var viewModel: ScannerViewModel
    let onReview: () -> Void

    var body: some View {
        let hasMatch = if case .matched = viewModel.status { true } else { false }
        if hasMatch || !viewModel.session.isEmpty || viewModel.actionError != nil {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                if case .matched(let match) = viewModel.status {
                    ScanMatchView(cardID: match.card.cardID, selectedVariant: $viewModel.selectedVariant) {
                        viewModel.addCurrentCard()
                    }
                }
                if let error = viewModel.actionError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
                if !viewModel.session.isEmpty {
                    if hasMatch { Divider() }
                    Button(action: onReview) {
                        LabeledContent(.scannerAddedThisSessionLabel) {
                            Text(.scannerReviewSessionButton(viewModel.addedCount))
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .background(.regularMaterial, in: .rect(cornerRadius: Constants.cornerRadius))
            .padding(.horizontal)
            .padding(.bottom, Constants.bottomPadding)
        }
    }
}
#endif
