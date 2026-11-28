struct ChangeAppIconUseCase {
    private let icons: any AppIconSwitching

    init(icons: any AppIconSwitching) {
        self.icons = icons
    }

    var isAvailable: Bool { icons.supportsAlternateIcons }
    var current: AppIcon { icons.current }

    /// Picking the icon already in use does nothing, so the system doesn't show its "icon changed" alert again.
    func execute(_ icon: AppIcon) async throws {
        guard icon != icons.current else { return }
        try await icons.setIcon(icon)
    }
}
