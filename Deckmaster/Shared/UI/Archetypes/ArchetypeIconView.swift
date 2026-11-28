import SwiftUI

/// An archetype as a circle: its card's art when it has one, else its initials.
/// Limitless names Pokémon for its icons, not images, so its archetypes use initials.
struct ArchetypeIconView: View {
    private enum Constants {
        static let initialsCount = 2
        static let fontScale: CGFloat = 0.4
    }

    let name: String
    var iconCardID: String?

    var body: some View {
        if let iconCardID {
            CardAvatarView(cardID: iconCardID)
        } else {
            Circle()
                .fill(.fill.secondary)
                .overlay {
                    GeometryReader { proxy in
                        Text(initials)
                            .font(.system(size: proxy.size.width * Constants.fontScale, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.secondary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
        }
    }

    /// "Rocket's Honchkrow" → "RH".
    private var initials: String {
        name.split(separator: " ")
            .prefix(Constants.initialsCount)
            .compactMap(\.first)
            .map { String($0).uppercased() }
            .joined()
    }
}
