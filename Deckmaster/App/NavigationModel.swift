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

    func show(_ item: SidebarItem, then routes: [Route] = []) {
        selection = item
        path = routes
    }
}
