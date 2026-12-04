import SwiftUI

/// Cards to choose, by set. Tapping one chooses it or lets it go; cards
/// already in the binder can't be chosen again.
struct BinderCardPickerGrid: View {
    private enum Constants {
        static let cellWidth: CGFloat = 90
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
        static let sectionSpacing: CGFloat = 24
        static let headerSpacing: CGFloat = 8
    }

    let sections: [BinderCardPickerViewData.Section]
    let binderCardIDs: Set<String>
    /// In the order they were chosen.
    @Binding var selection: [CollectibleCard]

    @ScaledMetric(relativeTo: .body) private var cellWidth = Constants.cellWidth

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                ForEach(sections) { section in
                    VStack(alignment: .leading, spacing: Constants.headerSpacing) {
                        Text(section.name)
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: cellWidth), spacing: Constants.columnSpacing)],
                            spacing: Constants.rowSpacing
                        ) {
                            ForEach(section.items) { item in
                                cell(item)
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }

    private func cell(_ item: BinderCardPickerViewData.Item) -> some View {
        let isInBinder = binderCardIDs.contains(item.id)
        let isSelected = selection.contains { $0.cardID == item.id }
        return Button {
            if isSelected {
                selection.removeAll { $0.cardID == item.id }
            } else {
                selection.append(item.card)
            }
        } label: {
            BinderPickerCardCell(item: item, isSelected: isSelected, isInBinder: isInBinder)
        }
        .buttonStyle(.plain)
        .disabled(isInBinder)
    }
}
