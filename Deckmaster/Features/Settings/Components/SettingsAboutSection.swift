import SwiftUI

struct SettingsAboutSection: View {
    private enum Constants {
        static let tcgdexURL = URL(string: "https://tcgdex.dev")!
        static let linkSymbol = "arrow.up.right.square"
        static let shortVersionKey = "CFBundleShortVersionString"
        static let buildKey = "CFBundleVersion"
        static let unknownVersion = "–"
    }

    var body: some View {
        Section(.settingsAboutHeader) {
            LabeledContent(.settingsVersionLabel) { Text(.settingsVersionValue(shortVersion, build)) }
            Link(destination: Constants.tcgdexURL) {
                Label(.settingsTcgdexLink, systemImage: Constants.linkSymbol)
            }
            SettingsCreditsView()
        }
    }

    private var shortVersion: String {
        Bundle.main.infoDictionary?[Constants.shortVersionKey] as? String ?? Constants.unknownVersion
    }

    private var build: String {
        Bundle.main.infoDictionary?[Constants.buildKey] as? String ?? Constants.unknownVersion
    }
}
