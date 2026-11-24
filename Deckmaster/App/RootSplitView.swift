import SwiftUI

struct RootSplitView: View {
    @Environment(NavigationModel.self) private var navigation
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        @Bindable var navigation = navigation
        NavigationSplitView {
            SidebarView(selection: $navigation.selection)
        } detail: {
            NavigationStack(path: $navigation.path) {
                SidebarDestinationView(item: navigation.selection)
                    .navigationDestination(for: Route.self) { route in
                        RouteDestinationView(route: route)
                    }
            }
        }
        .onChange(of: horizontalSizeClass, initial: true) { _, sizeClass in
            // Regular width always shows a detail column, so it starts on Collection.
            // Compact width starts on the sidebar, which is the home screen.
            if sizeClass == .regular, navigation.selection == nil {
                navigation.selection = .allSets
            }
        }
    }
}

#Preview(traits: .sampleData) {
    RootSplitView()
}
