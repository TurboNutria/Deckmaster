import SwiftUI

struct ScanTrayView: View {
    @Bindable var viewModel: ScannerViewModel
    let onReview: () -> Void

    var body: some View {
        let hasMatch = if case .matched = viewModel.status { true } else { false }
        if hasMatch || !viewModel.session.isEmpty || viewModel.actionError != nil {
            VStack(alignment: .leading, spacing: 12) {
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
                        LabeledContent("Added this session") {
                            Text("^[\(viewModel.addedCount) card](inflect: true) · Review")
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .background(.regularMaterial, in: .rect(cornerRadius: 24))
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
}
