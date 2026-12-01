import Observation

/// The sidebar selection and the detail path, so code can navigate too
/// (App Intents, links, "open the deck after importing").
/// Collapsing on compact width is left to `NavigationSplitView`.
@Observable
final class NavigationModel {
    var selection: SidebarItem? {
        didSet {
            if selection != oldValue { path = [] }
        }
    }

    var path: [Route] = []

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
}
