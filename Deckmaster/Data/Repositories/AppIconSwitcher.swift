import UIKit

/// The names match the alternate icon sets in Assets and the
/// `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES` build setting.
struct AppIconSwitcher {
    private enum Constants {
        static let prideIconName = "AppIcon-Pride"
        static let transIconName = "AppIcon-Trans"
    }

    var supportsAlternateIcons: Bool {
        UIApplication.shared.supportsAlternateIcons
    }

    var current: AppIcon {
        switch UIApplication.shared.alternateIconName {
        case Constants.prideIconName: .pride
        case Constants.transIconName: .trans
        default: .classic
        }
    }

    func setIcon(_ icon: AppIcon) async throws {
        try await UIApplication.shared.setAlternateIconName(iconName(for: icon))
    }

    /// nil is the primary icon.
    private func iconName(for icon: AppIcon) -> String? {
        switch icon {
        case .classic: nil
        case .pride: Constants.prideIconName
        case .trans: Constants.transIconName
        }
    }
}
