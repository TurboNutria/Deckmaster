import SwiftUI

struct AppIconSection: View {
    let selection: AppIcon
    let error: LocalizedStringResource?
    let onChoose: (AppIcon) -> Void

    var body: some View {
        Section {
            ForEach(AppIcon.allCases, id: \.self) { icon in
                AppIconRow(icon: icon, isSelected: icon == selection) {
                    onChoose(icon)
                }
            }
        } header: {
            Text(.settingsAppIconHeader)
        } footer: {
            if let error {
                Text(error).foregroundStyle(.red)
            }
        }
    }
}
