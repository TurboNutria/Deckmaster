import SwiftData
import SwiftUI

struct DecksView: View {
    @Binding var selection: Destination

    @Query(sort: \Deck.updatedAt, order: .reverse) private var decks: [Deck]

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(decks) { deck in
                    Button {
                        selection = .deck(deck.persistentModelID)
                    } label: {
                        DeckHeroCell(deck: deck)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .overlay {
            if decks.isEmpty {
                ContentUnavailableView(
                    "No decks yet",
                    systemImage: "rectangle.on.rectangle",
                    description: Text("Decks you build will appear here.")
                )
            }
        }
        .navigationTitle("Decks")
    }
}

/// The deck detail screen from the sketch: hero header with the Pokémon art
/// blended over a background, W/L and card count, then the card grid.
///
/// The `Suggested` section at the bottom is where the foundation-model
/// suggestions land; it is a placeholder until that work starts.
struct DeckDetailView: View {
    let deck: Deck

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 10)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                hero

                VStack(alignment: .leading, spacing: 6) {
                    Text(deck.name)
                        .font(.title.bold())
                    HStack(spacing: 16) {
                        Text("W: \(deck.wins)")
                        Text("L: \(deck.losses)")
                        Text("\(deck.cardCount) cards")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(deck.entries ?? []) { entry in
                        DeckEntryCell(entry: entry)
                    }
                }
                .padding(.horizontal, 20)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Suggested")
                        .font(.title3.bold())
                    Text("Foundation-model suggestions will go here.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 24)
        }
        .ignoresSafeArea(edges: .top)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(deck.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Edit deck", systemImage: "pencil") {}
                } label: {
                    Label("Deck settings", systemImage: "ellipsis")
                }
            }
        }
    }

    /// `MON` over `BACKGROUND`, blended — the three-layer header in the sketch.
    /// The art placeholder stands in until a hero card is chosen.
    private var hero: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.tertiarySystemFill), Color(.systemGroupedBackground)],
                startPoint: .top,
                endPoint: .bottom
            )

            Image(systemName: "photo.circle.fill")
                .font(.system(size: 124))
                .foregroundStyle(.tertiary)
                .padding(.top, 30)
        }
        .frame(height: 240)
    }
}

struct DeckEntryCell: View {
    let entry: DeckEntry

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 8)
                .fill(.quaternary)
                .aspectRatio(5.0 / 7.0, contentMode: .fit)

            if entry.quantity > 1 {
                Text("×\(entry.quantity)")
                    .font(.caption2.weight(.semibold))
                    .monospacedDigit()
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(.regularMaterial, in: .capsule)
                    .padding(5)
            }
        }
    }
}
