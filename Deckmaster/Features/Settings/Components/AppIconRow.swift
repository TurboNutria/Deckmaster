import SwiftUI

struct AppIconRow: View {
    private enum Constants {
        static let side: CGFloat = 44
        /// Close to the home screen's icon corners.
        static let cornerRadius: CGFloat = 10
        static let selectedSymbol = "checkmark"
    }

    let icon: AppIcon
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                preview
                    .resizable()
                    .scaledToFit()
                    .frame(width: Constants.side, height: Constants.side)
                    .clipShape(.rect(cornerRadius: Constants.cornerRadius, style: .continuous))
                    .accessibilityHidden(true)
                Text(name)
                Spacer()
                if isSelected {
                    Image(systemName: Constants.selectedSymbol)
                        .fontWeight(.semibold)
                        .foregroundStyle(.themeHighlight)
                }
            }
            .contentShape(.rect)
        }
        .tint(ThemeColor.themeText)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var preview: Image {
        switch icon {
        case .classic: Image(.appIconPreviewClassic)
        case .pride: Image(.appIconPreviewPride)
        case .trans: Image(.appIconPreviewTrans)
        }
    }

    private var name: LocalizedStringResource {
        switch icon {
        case .classic: .settingsAppIconClassicLabel
        case .pride: .settingsAppIconPrideLabel
        case .trans: .settingsAppIconTransLabel
        }
    }
}
