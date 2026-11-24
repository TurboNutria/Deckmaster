import DeckmasterDomain
import SwiftUI

struct SetProgressRow: View {
    let name: String
    let progress: SetProgress

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
            layout {
                Text(name)
                if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: 8) }
                Text(progress.fraction, format: .percent.precision(.fractionLength(0)))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            ProgressBarView(fraction: progress.fraction)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}
