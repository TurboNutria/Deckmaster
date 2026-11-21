import MapKit
import SwiftData
import SwiftUI

/// Tournaments: a map of where they were played, then the list. The sketch
/// blurs the map's bottom edge into the content; a soft mask does that here.
struct TournamentsView: View {
    @Query(sort: \Tournament.date, order: .reverse) private var tournaments: [Tournament]

    private var pinned: [Tournament] {
        tournaments.filter(\.hasCoordinates)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                map

                LazyVStack(spacing: 0) {
                    ForEach(Array(tournaments.enumerated()), id: \.element.id) { index, tournament in
                        if index > 0 {
                            Divider().padding(.leading, 16)
                        }
                        NavigationLink {
                            TournamentDetailView(tournament: tournament)
                        } label: {
                            TournamentRow(tournament: tournament)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(.background, in: .rect(cornerRadius: 16))
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 24)
        }
        .ignoresSafeArea(edges: .top)
        .background(Color(.systemGroupedBackground))
        .overlay {
            if tournaments.isEmpty {
                ContentUnavailableView(
                    "No tournaments yet",
                    systemImage: "trophy",
                    description: Text("Events you play will be pinned on the map.")
                )
            }
        }
        .navigationTitle("Tournaments")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var map: some View {
        Map {
            ForEach(pinned) { tournament in
                if let latitude = tournament.latitude, let longitude = tournament.longitude {
                    Marker(
                        tournament.name,
                        coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
                    )
                }
            }
        }
        .frame(height: 280)
        .mask {
            LinearGradient(
                stops: [
                    .init(color: .black, location: 0),
                    .init(color: .black, location: 0.78),
                    .init(color: .clear, location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .allowsHitTesting(false)
    }
}

struct TournamentDetailView: View {
    let tournament: Tournament

    var body: some View {
        List {
            Section {
                LabeledContent("Date", value: tournament.date.formatted(date: .abbreviated, time: .omitted))
                if let city = tournament.city {
                    LabeledContent("City", value: city)
                }
                LabeledContent("Record", value: "W: \(tournament.wins)  L: \(tournament.losses)")
                if let placement = tournament.placement {
                    LabeledContent("Placement", value: placement.formatted(.number))
                }
            }

            if let deck = tournament.deck {
                Section("Deck") {
                    Text(deck.name)
                }
            }
        }
        .navigationTitle(tournament.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
