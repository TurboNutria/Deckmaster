import SwiftUI

struct CatalogDownloadStatusView: View {
    let state: OnboardingViewModel.DownloadState
    let onRetry: () -> Void

    var body: some View {
        switch state {
        case .idle:
            ProgressView { Text("Preparing…") }
        case .downloading(let fraction):
            ProgressView(value: fraction) {
                Text("Downloading card index")
            } currentValueLabel: {
                Text(fraction, format: .percent.precision(.fractionLength(0)))
                    .monospacedDigit()
            }
        case .ready:
            Label("Card index ready", systemImage: "checkmark.circle.fill")
        case .failed(let message):
            VStack(alignment: .leading, spacing: 8) {
                Label {
                    Text(message)
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                }
                Button("Try again", action: onRetry)
                    .buttonStyle(.borderless)
            }
        }
    }
}
