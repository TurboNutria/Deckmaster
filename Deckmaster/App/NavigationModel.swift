import Observation

/// The sidebar selection and the detail path, so code can navigate too
/// (App Intents, links, "open the deck after importing").
/// Collapsing on compact width is left to `NavigationSplitView`.
///
/// The root view and its sheets get it passed in. Views below read it from the
/// environment as optional (`NavigationModel?`), because the non-optional form
/// traps when it's missing, and iPadOS has rendered views without it during a
/// background snapshot (TestFlight crash, build 0.1 (2)).
@Observable
final class NavigationModel {
    var selection: SidebarItem? {
        didSet {
            if selection != oldValue { path = [] }
        }
    }

    var path: [Route] = []

    /// A sheet a menu command asked for, presented by the root view.
    var sheet: AppSheet?

    /// Goes up each time a command asks to search cards, so the Collection
    /// page can focus its search field.
    private(set) var searchRequests = 0

    /// Set when the clipboard held no PTCGL list to start a deck from.
    var isShowingNoClipboardList = false

    /// A sidebar tap. Tapping the item already shown goes back to its first
    /// page, as tapping the current tab does.
    func select(_ item: SidebarItem?) {
        if item == selection {
            path = []
        } else {
            selection = item
        }
    }

    func show(_ item: SidebarItem, then routes: [Route] = []) {
        selection = item
        path = routes
    }

    /// Collection's search field, focused.
    func searchCards() {
        show(.allSets)
        searchRequests += 1
    }

    /// The import review for a PTCGL list, or a note that there isn't one.
    func newDeck(fromClipboard text: String?) {
        guard let text, !PTCGLCodec.decode(text).list.entries.isEmpty else {
            isShowingNoClipboardList = true
            return
        }
        sheet = .newDeckFromList(text)
    }
}
