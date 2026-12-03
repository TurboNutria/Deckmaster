import SwiftUI

struct TcgdexLinkRow: View {
    private enum Constants {
        static let url = URL(string: "https://tcgdex.dev")!
        static let symbol = "arrow.up.right"
        static let spacing: CGFloat = 4
    }

    var body: some View {
        Link(destination: Constants.url) {
            LabeledContent {
                Image(systemName: Constants.symbol)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            } label: {
                VStack(alignment: .leading, spacing: Constants.spacing) {
                    Text(.settingsTcgdexLink)
                    Text(.settingsCreditsLabel)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
