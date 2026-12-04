import SwiftUI

/// A spinner that waits a moment before it shows, so an image that comes from
/// disk in a few milliseconds doesn't flash one while scrolling.
struct DelayedProgressView: View {
    private enum Constants {
        static let delay: Duration = .milliseconds(250)
        static let fadeDuration = 0.2
    }

    @State private var isShown = false

    var body: some View {
        ProgressView()
            .opacity(isShown ? 1 : .zero)
            .task {
                guard (try? await Task.sleep(for: Constants.delay)) != nil else { return }
                withAnimation(.easeIn(duration: Constants.fadeDuration)) {
                    isShown = true
                }
            }
    }
}
