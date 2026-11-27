import SwiftUI

struct SetProgressRow: View {
    private enum Constants {
        static let spacing: CGFloat = 6
        static let stackedSpacing: CGFloat = 2
        static let percentSpacing: CGFloat = 8
    }

    let name: String
    let progress: SetProgress

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Constants.stackedSpacing))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
            layout {
                Text(name)
                if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: Constants.percentSpacing) }
                Text(progress.fraction, format: .wholePercent)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            ProgressBarView(fraction: progress.fraction)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}
