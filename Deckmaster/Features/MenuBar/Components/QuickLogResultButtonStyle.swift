#if os(macOS)
import SwiftUI

/// A solid capsule in the result's colour. The system's prominent style washes
/// out under the menu bar window's material and greys out when the window
/// isn't key, so neither white nor dark text stays readable on it.
struct QuickLogResultButtonStyle: ButtonStyle {
    private enum Constants {
        static let verticalPadding: CGFloat = 10
        /// Dark text clears 4.5:1 on the system green, red and grey alike.
        static let labelOpacity = 0.85
        static let pressedOpacity = 0.7
    }

    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.semibold)
            .foregroundStyle(.black.opacity(Constants.labelOpacity))
            .frame(maxWidth: .infinity)
            .padding(.vertical, Constants.verticalPadding)
            .background(tint, in: .capsule)
            .opacity(configuration.isPressed ? Constants.pressedOpacity : 1)
            .contentShape(.capsule)
    }
}
#endif
