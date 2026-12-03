#if os(macOS)
import SwiftUI

/// The trainer at the foot of the Mac sidebar; opens Settings.
struct SidebarProfileFooter: View {
    private enum Constants {
        static let avatarSide: CGFloat = 28
        static let spacing: CGFloat = 8
        /// Lines the avatar up with the rows' icons above it.
        static let horizontalPadding: CGFloat = 20
        static let verticalPadding: CGFloat = 12
    }

    let name: String
    let avatar: TrainerAvatar

    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Button {
            openSettings()
        } label: {
            HStack(spacing: Constants.spacing) {
                TrainerAvatarView(avatar: avatar)
                    .frame(width: Constants.avatarSide, height: Constants.avatarSide)
                    .accessibilityHidden(true)
                Text(name)
                    .lineLimit(1)
                Spacer(minLength: .zero)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.vertical, Constants.verticalPadding)
        .accessibilityHint(Text(.sidebarSettingsButton))
    }
}
#endif
