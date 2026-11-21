import SwiftData
import SwiftUI

/// The Home screen from the sketch: trainer header, then a preview of each of
/// the three sections. The section headers navigate, which is how the sketch
/// gets around without a tab bar — and it still earns its place with one,
/// because Home is the only place the three sections sit side by side.
struct HomeView: View {
    @Binding var selection: Destination

    @Query private var recentSets: [CachedSet]
    @Query private var collected: [CollectedCard]

    @Query(sort: \Deck.updatedAt, order: .reverse) private var decks: [Deck]
    @Query(sort: \Tournament.date, order: .reverse) private var tournaments: [Tournament]

    init(selection: Binding<Destination>) {
        _selection = selection

        var descriptor = FetchDescriptor<CachedSet>(
            sortBy: [SortDescriptor(\.releaseDate, order: .reverse)]
        )
        descriptor.fetchLimit = 8
        _recentSets = Query(descriptor)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                section("Collection", destination: .collection) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(recentSets) { set in
                                Button {
                                    selection = .set(set.setID)
                                } label: {
                                    ExpansionChip(set: set, owned: ownedCount(in: set))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .scrollClipDisabled()
                }

                section("Decks", destination: .decks) {
                    VStack(spacing: 10) {
                        ForEach(decks.prefix(3)) { deck in
                            Button {
                                selection = .deck(deck.persistentModelID)
                            } label: {
                                DeckHeroCell(deck: deck)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                }

                section("Tournaments", destination: .tournaments) {
                    VStack(spacing: 0) {
                        ForEach(Array(tournaments.prefix(3).enumerated()), id: \.element.id) { index, tournament in
                            if index > 0 {
                                Divider().padding(.leading, 16)
                            }
                            Button {
                                selection = .tournament(tournament.persistentModelID)
                            } label: {
                                TournamentRow(tournament: tournament)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .background(.background, in: .rect(cornerRadius: 16))
                    .padding(.horizontal, 20)
                }
            }
            .padding(.vertical, 12)
        }
        .background(Color(.systemGroupedBackground))
        // A title is not decoration here: without one the navigation bar
        // collapses, and with it goes the sidebar toggle.
        .navigationTitle("AURA")
    }

    /// Section header + content. The header is the navigation affordance the
    /// sketch draws as `COLLECTION →`.
    private func section(
        _ title: String,
        destination: Destination,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                selection = destination
            } label: {
                HStack(spacing: 4) {
                    Text(title)
                        .font(.title2.bold())
                    Image(systemName: "chevron.right")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .padding(.horizontal, 20)
            }
            .buttonStyle(.plain)

            content()
        }
    }

    /// Cards owned from this set.
    ///
    /// TCGdex card ids are `<setID>-<localId>`, so ownership can be counted by
    /// prefix without loading the set's card list. Distinct cards, not copies:
    /// owning four of one card is not four cards towards completion.
    private func ownedCount(in set: CachedSet) -> Int {
        let prefix = "\(set.setID)-"
        let ids = collected.lazy
            .filter { $0.cardID.hasPrefix(prefix) && $0.quantity > 0 }
            .map(\.cardID)
        return Set(ids).count
    }
}

/// An expansion chip: code, completion percentage and a progress bar — the
/// "igual que Live" presentation from the concept note.
struct ExpansionChip: View {
    let set: CachedSet
    let owned: Int

    private var fraction: Double {
        guard set.officialCardCount > 0 else { return 0 }
        return min(Double(owned) / Double(set.officialCardCount), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(set.setID.uppercased())
                    .font(.headline)
                    .lineLimit(1)
                Text(fraction.formatted(.percent.precision(.fractionLength(0))))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: fraction)
                .progressViewStyle(.linear)
        }
        .padding(.horizontal, 13)
        .padding(.top, 12)
        .padding(.bottom, 13)
        .frame(width: 104, alignment: .leading)
        .background(.background, in: .rect(cornerRadius: 14))
    }
}

/// The hero cell reused by Home and the Decks list: avatar, name, W/L record.
struct DeckHeroCell: View {
    let deck: Deck

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "photo.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)

            VStack(alignment: .leading, spacing: 4) {
                Text(deck.name)
                    .font(.headline)
                HStack(spacing: 14) {
                    Text("W: \(deck.wins)")
                    Text("L: \(deck.losses)")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(.background, in: .rect(cornerRadius: 16))
    }
}

struct TournamentRow: View {
    let tournament: Tournament

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(tournament.name)
                    .font(.headline)
                HStack(spacing: 14) {
                    Text("W: \(tournament.wins)")
                    Text("L: \(tournament.losses)")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            if let placement = tournament.placement {
                Text(placement.formatted(.number))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }

            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .contentShape(.rect)
    }
}
