import SwiftUI

/// A theme at a glance: its page colour with a row tile, its main colour and
/// its highlight on top. Draws whichever theme the environment carries.
struct ThemeSwatchView: View {
    private enum Constants {
        /// Close to the app icon previews' corners.
        static let cornerRadius: CGFloat = 10
        static let borderWidth: CGFloat = 0.5
        static let insetRatio: CGFloat = 0.14
        static let dotRatio: CGFloat = 0.34
        static let dotOverlapRatio: CGFloat = -0.08
    }

    var body: some View {
        GeometryReader { proxy in
            let side = proxy.size.width
            let shape = RoundedRectangle(cornerRadius: Constants.cornerRadius, style: .continuous)
            ZStack(alignment: .bottomTrailing) {
                shape.fill(.themeGroupedBackground)
                RoundedRectangle(cornerRadius: Constants.cornerRadius / 2, style: .continuous)
                    .fill(.themeSurface)
                    .padding(side * Constants.insetRatio)
                HStack(spacing: side * Constants.dotOverlapRatio) {
                    Circle().fill(.themeAccent)
                    Circle().fill(.themeHighlight)
                }
                .frame(height: side * Constants.dotRatio)
                .padding(side * Constants.insetRatio)
            }
            .overlay(shape.strokeBorder(.separator, lineWidth: Constants.borderWidth))
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
