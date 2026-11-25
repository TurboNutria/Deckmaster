import SwiftUI

/// Shown while art loads, or for cards TCGdex has no image for.
struct CardPlaceholderView: View {
    var body: some View {
        Rectangle()
            .fill(.fill.tertiary)
            .overlay {
                Image(systemName: "rectangle.portrait")
                    .font(.title3)
                    .foregroundStyle(.tertiary)
            }
    }
}
