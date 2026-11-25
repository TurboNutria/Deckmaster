import SwiftUI

struct ProfileSettingsRow: View {
    let name: String
    let avatar: TrainerAvatar

    var body: some View {
        HStack(spacing: 14) {
            TrainerAvatarView(avatar: avatar)
                .frame(width: 52, height: 52)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(name.isEmpty ? String(localized: "Trainer") : name)
                    .font(.headline)
                Text("Name and avatar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
