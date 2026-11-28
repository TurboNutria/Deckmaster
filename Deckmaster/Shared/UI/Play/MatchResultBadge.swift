import SwiftUI

/// The result as a tinted letter in a rounded square: "W" on green.
struct MatchResultBadge: View {
    private enum Constants {
        static let cornerFraction: CGFloat = 0.25
        static let fontFraction: CGFloat = 0.5
        static let backgroundOpacity = 0.18
    }

    let result: MatchResult

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            RoundedRectangle(cornerRadius: side * Constants.cornerFraction)
                .fill(result.tint.opacity(Constants.backgroundOpacity))
                .overlay {
                    Text(result.letter)
                        .font(.system(size: side * Constants.fontFraction, weight: .bold, design: .rounded))
                        .foregroundStyle(result.tint)
                }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(Text(result.title))
    }
}
