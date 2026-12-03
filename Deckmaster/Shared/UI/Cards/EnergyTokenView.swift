import SwiftUI

/// An Energy type as a round token in its colour, with a glyph close in
/// spirit to the printed symbol. It takes the width it's given; a rim in the
/// surface colour keeps overlapping tokens apart.
struct EnergyTokenView: View {
    private enum Constants {
        static let glyphScale: CGFloat = 0.55
        static let rimWidth: CGFloat = 2
    }

    let type: CardHue

    var body: some View {
        Circle()
            .fill(Color(platformColor: type.color))
            .overlay {
                GeometryReader { proxy in
                    Image(systemName: type.glyphName)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.white)
                        .frame(width: proxy.size.width * Constants.glyphScale, height: proxy.size.height * Constants.glyphScale)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
            .overlay {
                Circle().strokeBorder(.themeSurface, lineWidth: Constants.rimWidth)
            }
            .aspectRatio(1, contentMode: .fit)
            .accessibilityHidden(true)
    }
}

private extension CardHue {
    var glyphName: String {
        switch self {
        case .grass: "leaf.fill"
        case .fire: "flame.fill"
        case .water: "drop.fill"
        case .lightning: "bolt.fill"
        case .psychic: "eye.fill"
        case .fighting: "figure.martial.arts"
        case .darkness: "moon.fill"
        case .metal: "gearshape.fill"
        case .dragon: "lizard.fill"
        case .fairy: "sparkle"
        case .colorless, .item, .supporter, .stadium, .tool: "star.fill"
        }
    }
}
