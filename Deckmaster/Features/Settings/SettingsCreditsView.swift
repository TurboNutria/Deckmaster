import SwiftUI

struct SettingsCreditsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Card data and images from TCGdex.")
            Text("Deckmaster is not affiliated with The Pokémon Company, Nintendo, Creatures or Game Freak.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
