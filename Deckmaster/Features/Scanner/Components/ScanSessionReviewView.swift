// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI

/// Everything added since the scanner opened, with undo per line.
struct ScanSessionReviewView: View {
    private enum Constants {
        static let emptySymbol = "camera.viewfinder"
    }

    let viewModel: ScannerViewModel

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.session) { entry in
                    ScanSessionRow(entry: entry) {
                        viewModel.undo(entry)
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .overlay {
                if viewModel.session.isEmpty {
                    ContentUnavailableView(.scannerReviewEmptyLabel, systemImage: Constants.emptySymbol)
                }
            }
            .navigationTitle(.scannerReviewTitle(viewModel.addedCount))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) { dismiss() }
                }
            }
        }
    }
}
#endif
