import SwiftUI

extension View {
    /// Replaces a grouped List's or Form's page color. Rows keep the system
    /// color unless they also get `themedRowBackground()`.
    func themedGroupedList() -> some View {
        scrollContentBackground(.hidden)
            .background(.themeGroupedBackground)
    }

    /// A glass button filled with the main colour. The app's text colour
    /// would otherwise replace the label's usual white.
    func themedProminentButtonStyle() -> some View {
        buttonStyle(.glassProminent)
            .foregroundStyle(.themeOnAccent)
    }

    /// The theme's surface behind list rows.
    func themedRowBackground() -> some View {
        listRowBackground(Rectangle().fill(.themeSurface))
    }
}
