import SwiftUI

/// The binder's cards in its order. Drag one to move it (iOS 27 and later);
/// its menu puts it on the cover or takes it out of the binder.
struct BinderCardGrid: View {
    private enum Constants {
        static let cellWidth: CGFloat = 100
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
        static let addToCoverSymbol = "book.closed"
        static let removeFromCoverSymbol = "book.closed.fill"
        static let removeSymbol = "trash"
    }

    let items: [BinderDetailViewData.Item]
    let isCoverFull: Bool
    let onToggleCover: (String) -> Void
    let onRemove: (String) -> Void
    let onMove: ([String], String?) -> Void

    @ScaledMetric(relativeTo: .body) private var cellWidth = Constants.cellWidth

    var body: some View {
        // Dragging to reorder needs iOS 27 or macOS 27; before that the order is fixed.
        if #available(iOS 27, macOS 27, *) {
            grid { cells.reorderable() }
                .reorderContainer(for: BinderDetailViewData.Item.self) { difference in
                    switch difference.destination.position {
                    case .before(let id): onMove(difference.sources, id)
                    case .end: onMove(difference.sources, nil)
                    }
                }
        } else {
            grid { cells }
        }
    }

    private func grid(@ViewBuilder content: () -> some View) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing, content: content)
    }

    private var cells: ForEach<[BinderDetailViewData.Item], BinderDetailViewData.Item.ID, some View> {
        ForEach(items) { item in
            NavigationLink(value: Route.card(id: item.id)) {
                BinderCardCell(item: item)
            }
            .buttonStyle(.plain)
            .contextMenu {
                if item.isOnCover {
                    Button(.binderDetailRemoveFromCoverButton, systemImage: Constants.removeFromCoverSymbol) { onToggleCover(item.id) }
                } else {
                    Button(.binderDetailAddToCoverButton, systemImage: Constants.addToCoverSymbol) { onToggleCover(item.id) }
                        .disabled(isCoverFull)
                }
                Button(.binderDetailRemoveButton, systemImage: Constants.removeSymbol, role: .destructive) { onRemove(item.id) }
            }
        }
    }
}
