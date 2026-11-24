import SwiftUI

struct SettingsAboutSection: View {
    static let tcgdexURL = URL(string: "https://tcgdex.dev")!

    var body: some View {
        Section("About") {
            LabeledContent("Version", value: version)
            Link(destination: Self.tcgdexURL) {
                Label("TCGdex", systemImage: "arrow.up.right.square")
            }
            SettingsCreditsView()
        }
    }

    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "–"
        let build = info?["CFBundleVersion"] as? String ?? "–"
        return "\(short) (\(build))"
    }
}
