import SwiftUI

/// A thin completion bar, as used by set rows.
struct ProgressBarView: View {
    let fraction: Double

    var body: some View {
        ProgressView(value: fraction)
            .progressViewStyle(.linear)
            .accessibilityValue(Text(fraction, format: .percent.precision(.fractionLength(0))))
    }
}
