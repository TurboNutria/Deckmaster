import SwiftUI

struct CatalogRefreshStatusView: View {
    let state: CatalogUpdater.State
    let lastUpdated: Date?

    var body: some View {
        switch state {
        case .updating(let fraction):
            ProgressView(value: fraction) {
                Text(fraction, format: .percent.precision(.fractionLength(0)))
                    .monospacedDigit()
                    .foregroundStyle(Color.secondary)
            }
        case .failed(let message):
            Text(message)
                .foregroundStyle(.red)
        case .idle:
            Group {
                if let lastUpdated {
                    Text("Updated \(lastUpdated, format: .relative(presentation: .named))")
                } else {
                    Text("Not updated yet")
                }
            }
            .foregroundStyle(Color.secondary)
        }
    }
}
