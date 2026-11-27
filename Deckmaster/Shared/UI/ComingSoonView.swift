import SwiftUI

/// Root of an area that ships in a later milestone.
struct ComingSoonView: View {
    let title: LocalizedStringResource
    let systemImage: String

    var body: some View {
        ContentUnavailableView {
            Label { Text(title) } icon: { Image(systemName: systemImage) }
        } description: {
            Text(.commonComingSoonLabel)
        }
        .navigationTitle(Text(title))
    }
}
