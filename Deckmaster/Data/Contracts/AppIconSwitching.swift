protocol AppIconSwitching {
    /// False where the system doesn't allow it, such as on Mac.
    var supportsAlternateIcons: Bool { get }
    var current: AppIcon { get }
    func setIcon(_ icon: AppIcon) async throws
}

extension AppIconSwitcher: AppIconSwitching {}
