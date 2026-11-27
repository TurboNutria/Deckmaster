import SwiftUI

struct SettingsCreditsView: View {
    private enum Constants {
        static let spacing: CGFloat = 6
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(.settingsCreditsLabel)
            Text(.settingsDisclaimerLabel)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
