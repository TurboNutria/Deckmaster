import SwiftUI

/// A large, tappable section title that folds its section, drawn the same on every width.
struct SidebarSectionHeader: View {
    private enum Constants {
        static let chevronSymbol = "chevron.down"
        static let collapsedRotation: Double = -90
    }

    let title: LocalizedStringResource
    @Binding var isExpanded: Bool

    var body: some View {
        Button {
            withAnimation { isExpanded.toggle() }
        } label: {
            HStack {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(Color.primary)
                Spacer()
                Image(systemName: Constants.chevronSymbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .rotationEffect(.degrees(isExpanded ? .zero : Constants.collapsedRotation))
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .textCase(nil)
        .accessibilityAddTraits(.isHeader)
        .accessibilityValue(isExpanded ? Text(.sidebarSectionExpandedLabel) : Text(.sidebarSectionCollapsedLabel))
    }
}
