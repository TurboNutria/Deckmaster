import SwiftUI

extension View {
    /// Replaces a grouped List's or Form's page color. Rows keep the system
    /// color unless they also get `.listRowBackground(Color.themeSurface)`.
    func themedGroupedList() -> some View {
        scrollContentBackground(.hidden)
            .background(.themeGroupedBackground)
    }
}
