#if os(macOS)
import AppKit
import SwiftUI

/// The PTCGL clipboard both ways, and the way into the app.
struct QuickLogFooter: View {
    private enum Constants {
        static let spacing: CGFloat = 2
    }

    let deck: Deck?

    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            if let deck {
                QuickLogCopyListButton(deck: deck)
            }
            Button(.commandsNewDeckFromClipboardButton) {
                openApp()
                navigation?.newDeck(fromClipboard: Pasteboard.string)
            }
            Button(.quickLogOpenAppButton) { openApp() }
            SettingsLink {
                Text(.quickLogSettingsButton)
            }
        }
        .buttonStyle(.borderless)
    }

    /// The main window, opened again if it was closed.
    private func openApp() {
        NSApp.activate()
        if !NSApp.windows.contains(where: { $0.identifier?.rawValue.hasPrefix(MainWindow.id) == true && $0.isVisible }) {
            openWindow(id: MainWindow.id)
        }
    }
}
#endif
