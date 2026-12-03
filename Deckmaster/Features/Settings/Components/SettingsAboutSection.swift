import SwiftUI

struct SettingsAboutSection: View {
    private enum Constants {
        static let shortVersionKey = "CFBundleShortVersionString"
        static let buildKey = "CFBundleVersion"
        static let unknownVersion = "–"
    }

    var body: some View {
        Section {
            LabeledContent(.settingsVersionLabel) { Text(.settingsVersionValue(shortVersion, build)) }
            TcgdexLinkRow()
        } header: {
            Text(.settingsAboutHeader)
        } footer: {
            Text(.settingsDisclaimerLabel)
        }
    }

    private var shortVersion: String {
        Bundle.main.infoDictionary?[Constants.shortVersionKey] as? String ?? Constants.unknownVersion
    }

    private var build: String {
        Bundle.main.infoDictionary?[Constants.buildKey] as? String ?? Constants.unknownVersion
    }
}
