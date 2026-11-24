import SwiftUI

struct CatalogRefreshRow: View {
    let state: CatalogUpdater.State
    let lastUpdated: Date?
    let onUpdate: () -> Void

    var body: some View {
        Button(action: onUpdate) {
            VStack(alignment: .leading, spacing: 6) {
                Label("Update card data", systemImage: "arrow.clockwise")
                CatalogRefreshStatusView(state: state, lastUpdated: lastUpdated)
                    .font(.footnote)
            }
        }
        .disabled(isUpdating)
    }

    private var isUpdating: Bool {
        if case .updating = state { true } else { false }
    }
}
