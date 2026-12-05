import SwiftUI

/// A sidebar section that folds. On iOS its title is large and tappable;
/// on the Mac it's the system's small header, with the chevron that shows on hover.
struct SidebarSection<Content: View>: View {
    let title: LocalizedStringResource
    @Binding var isExpanded: Bool
    @ViewBuilder let content: Content

    var body: some View {
        #if os(macOS)
        Section(isExpanded: $isExpanded) {
            content
        } header: {
            Text(title)
        }
        #else
        Section {
            if isExpanded {
                content
            }
        } header: {
            SidebarSectionHeader(title: title, isExpanded: $isExpanded)
        }
        #endif
    }
}
