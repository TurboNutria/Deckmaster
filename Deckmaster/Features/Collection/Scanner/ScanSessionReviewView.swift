import SwiftUI

/// Everything added since the scanner opened, with undo per line.
struct ScanSessionReviewView: View {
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
            }
            .overlay {
                if viewModel.session.isEmpty {
                    ContentUnavailableView("Nothing added yet", systemImage: "camera.viewfinder")
                }
            }
            .navigationTitle(Text("Added · \(viewModel.addedCount)"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
