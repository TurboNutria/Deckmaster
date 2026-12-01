import SwiftData
import SwiftUI

/// Chooses cards from the collection to add to a binder. Cards already in
/// it show as added.
struct BinderCardPickerView: View {
    let binderCardIDs: Set<String>
    let onAdd: ([CollectibleCard]) -> Void

    @Query(sort: \OwnedCard.addedAt) private var owned: [OwnedCard]
    @State private var searchText = ""
    @State private var selection: [CollectibleCard] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            BinderCardPickerGrid(
                owned: owned,
                searchText: searchText,
                binderCardIDs: binderCardIDs,
                selection: $selection
            )
            .background(.themeGroupedBackground)
            .navigationTitle(.binderPickerTitle)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: Text(.binderPickerSearchPrompt))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton, role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(selection.isEmpty ? .binderPickerAddNoneButton : .binderPickerAddButton(selection.count), role: .confirm) {
                        onAdd(selection)
                        dismiss()
                    }
                    .disabled(selection.isEmpty)
                }
            }
        }
    }
}
