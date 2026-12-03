#if canImport(UIKit)
import UIKit
#endif

/// The Mac has no alternate icons, so there it reports no support and
/// Settings hides the picker. The names match the alternate icon sets in Assets and the
/// `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES` build setting.
struct AppIconSwitcher {
    private enum Constants {
        static let prideIconName = "AppIcon-Pride"
        static let transIconName = "AppIcon-Trans"
    }

    var supportsAlternateIcons: Bool {
        #if canImport(UIKit)
        UIApplication.shared.supportsAlternateIcons
        #else
        false
        #endif
    }

    var current: AppIcon {
        #if canImport(UIKit)
        switch UIApplication.shared.alternateIconName {
        case Constants.prideIconName: .pride
        case Constants.transIconName: .trans
        default: .classic
        }
        #else
        .classic
        #endif
    }

    func setIcon(_ icon: AppIcon) async throws {
        #if canImport(UIKit)
        try await UIApplication.shared.setAlternateIconName(iconName(for: icon))
        #endif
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
