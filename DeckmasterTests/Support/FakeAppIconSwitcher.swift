@testable import Deckmaster

final class FakeAppIconSwitcher: AppIconSwitching {
    var supportsAlternateIcons = true
    var current: AppIcon = .classic
    var failure: (any Error)?
    private(set) var changeCount = 0

    func setIcon(_ icon: AppIcon) async throws {
        if let failure { throw failure }
        changeCount += 1
        current = icon
    }
}
