import SwiftUI

/// Stands in for screens of later M1 steps. Not localized on purpose: it goes away.
struct PlaceholderView: View {
    let title: String
    let systemImage: String
    let message: String
    var next: Route?

    var body: some View {
        ContentUnavailableView {
            Label { Text(verbatim: title) } icon: { Image(systemName: systemImage) }
        } description: {
            Text(verbatim: message)
        } actions: {
            if let next {
                NavigationLink(value: next) { Text(verbatim: "Push \(next)") }
            }
        }
        .navigationTitle(Text(verbatim: title))
    }
}
