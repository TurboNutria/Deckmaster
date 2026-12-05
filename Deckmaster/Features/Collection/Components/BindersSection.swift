import SwiftData
import SwiftUI

/// The binders shelf, between the featured cards and the sets. It ends on a
/// tile that creates a binder, so the shelf is there before the first one.
struct BindersSection: View {
    private enum Constants {
        static let tileWidth: CGFloat = 110
        static let spacing: CGFloat = 12
        static let tileSpacing: CGFloat = 12
    }

    @Query(sort: [SortDescriptor(\Binder.sortOrder), SortDescriptor(\Binder.createdAt)]) private var binders: [Binder]
    @State private var isCreating = false
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @Environment(\.dependencies) private var dependencies
    @ScaledMetric(relativeTo: .body) private var tileWidth = Constants.tileWidth

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(.collectionBindersHeader)
                .font(.title3.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Constants.tileSpacing) {
                    ForEach(binders) { binder in
                        NavigationLink(value: Route.binder(id: binder.uuid)) {
                            BinderTileView(binder: binder, width: tileWidth)
                        }
                        .buttonStyle(.plain)
                    }
                    Button { isCreating = true } label: {
                        NewBinderTileView(width: tileWidth)
                    }
                    .buttonStyle(.plain)
                }
            }
            .scrollIndicators(.hidden)
        }
        .binderNameAlert(.bindersNewTitle, confirmLabel: .bindersCreateButton, isPresented: $isCreating) { name in
            // A failed save leaves the shelf as it was; there's nothing to show it on.
            guard let binderID = try? CreateBinderUseCase(binders: dependencies.binders).execute(name: name) else { return }
            navigation?.path.append(.binder(id: binderID))
        }
    }
}
