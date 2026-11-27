import SwiftUI

struct CatalogRefreshRow: View {
    private enum Constants {
        static let spacing: CGFloat = 6
        static let symbol = "arrow.clockwise"
    }

    let state: CatalogUpdater.State
    let lastUpdated: Date?
    let onUpdate: () -> Void

    var body: some View {
        Button(action: onUpdate) {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                Label(.settingsUpdateCatalogButton, systemImage: Constants.symbol)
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
