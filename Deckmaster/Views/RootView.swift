import SwiftData
import SwiftUI

/// Where the app can be. One value drives both layouts.
enum Destination: Hashable {
    case home
    case collection
    case decks
    case tournaments
    case set(String)
    case deck(PersistentIdentifier)
    case tournament(PersistentIdentifier)

    /// The section a nested destination belongs to.
    ///
    /// The compact layout has no nested rows, so a selection pointing at one
    /// falls back here when the device folds.
    var section: Destination {
        switch self {
        case .set: .collection
        case .deck: .decks
        case .tournament: .tournaments
        default: self
        }
    }
}

/// The app's root: a tab bar when compact, a split view when regular.
///
/// This adapts by hand rather than with `.tabViewStyle(.sidebarAdaptable)`.
/// That style does produce a sidebar, but its `TabSection` headers never
/// rendered — the sidebar came out as one flat list of rows no matter how the
/// sections were arranged (children only, children plus a static tab, with and
/// without conditionals inside). Since the whole point of the open layout is
/// decks nested under Decks and tournaments under Tournaments, a `List` with
/// real `Section`s is the honest tool: it nests exactly as written.
///
/// The cost is that the adaptation is explicit — two containers, switched on
/// size class — instead of one container adapting itself. Worth it for a
/// structure that actually appears.
struct RootView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var selection: Destination = .home

    @Query private var recentSets: [CachedSet]
    @Query(sort: \Deck.updatedAt, order: .reverse) private var decks: [Deck]
    @Query(sort: \Tournament.date, order: .reverse) private var tournaments: [Tournament]

    init() {
        // The sidebar lists a handful of expansions, not the whole catalog —
        // there are several hundred. Most recently released wins.
        var descriptor = FetchDescriptor<CachedSet>(
            sortBy: [SortDescriptor(\.releaseDate, order: .reverse)]
        )
        descriptor.fetchLimit = 6
        _recentSets = Query(descriptor)
    }

    private var showsSidebar: Bool {
        horizontalSizeClass == .regular
    }

    /// `List` selection is optional; the app's is not. A nil write means the
    /// list deselected, which should leave the current destination alone.
    private var listSelection: Binding<Destination?> {
        Binding(
            get: { selection },
            set: { if let new = $0 { selection = new } }
        )
    }

    var body: some View {
        Group {
            if showsSidebar {
                splitView
            } else {
                tabView
            }
        }
        .onChange(of: horizontalSizeClass) { _, _ in
            if !showsSidebar {
                selection = selection.section
            }
        }
    }

    // MARK: - Regular width

    private var splitView: some View {
        NavigationSplitView {
            List(selection: listSelection) {
                Label("Home", systemImage: "house")
                    .tag(Destination.home)

                Section("Collection") {
                    Label("All Expansions", systemImage: "square.grid.2x2")
                        .tag(Destination.collection)
                    ForEach(recentSets) { set in
                        Label(set.name, systemImage: "rectangle.stack")
                            .tag(Destination.set(set.setID))
                    }
                }

                Section("Decks") {
                    Label("All Decks", systemImage: "rectangle.on.rectangle")
                        .tag(Destination.decks)
                    ForEach(decks) { deck in
                        Label(deck.name, systemImage: "photo.circle")
                            .tag(Destination.deck(deck.persistentModelID))
                    }
                }

                Section("Tournaments") {
                    Label("All Tournaments", systemImage: "trophy")
                        .tag(Destination.tournaments)
                    ForEach(tournaments) { tournament in
                        Label(tournament.name, systemImage: "mappin.and.ellipse")
                            .tag(Destination.tournament(tournament.persistentModelID))
                    }
                }
            }
            .listStyle(.sidebar)
            .navigationTitle("Deckmaster")
        } detail: {
            NavigationStack {
                detail(for: selection)
            }
        }
    }

    // MARK: - Compact width

    private var tabView: some View {
        TabView(selection: $selection) {
            Tab("Home", systemImage: "house", value: Destination.home) {
                NavigationStack { HomeView(selection: $selection) }
            }
            Tab("Collection", systemImage: "square.grid.2x2", value: Destination.collection) {
                NavigationStack { CollectionView() }
            }
            Tab("Decks", systemImage: "rectangle.on.rectangle", value: Destination.decks) {
                NavigationStack { DecksView(selection: $selection) }
            }
            Tab("Tournaments", systemImage: "trophy", value: Destination.tournaments) {
                NavigationStack { TournamentsView() }
            }
        }
    }

    // MARK: - Detail

    @ViewBuilder
    private func detail(for destination: Destination) -> some View {
        switch destination {
        case .home:
            HomeView(selection: $selection)
        case .collection:
            CollectionView()
        case .decks:
            DecksView(selection: $selection)
        case .tournaments:
            TournamentsView()
        case .set(let setID):
            SetDetailView(setID: setID)
        case .deck(let id):
            if let deck = decks.first(where: { $0.persistentModelID == id }) {
                DeckDetailView(deck: deck)
            } else {
                // The deck was deleted while selected.
                ContentUnavailableView("Deck not found", systemImage: "rectangle.on.rectangle")
            }
        case .tournament(let id):
            if let tournament = tournaments.first(where: { $0.persistentModelID == id }) {
                TournamentDetailView(tournament: tournament)
            } else {
                ContentUnavailableView("Tournament not found", systemImage: "trophy")
            }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(SampleData.previewContainer())
}
