import MapKit
import SwiftUI

/// The venues of tournaments played, each opening its tournament.
struct PlayMapView: View {
    private enum Constants {
        static let height: CGFloat = 180
        static let cornerRadius: CGFloat = 16
        static let pinSymbol = "trophy.fill"
        static let pinPadding: CGFloat = 8
        /// How much a lone venue shows around it; fitting one point zooms all the way in.
        static let singleVenueSpan: CLLocationDistance = 5_000
    }

    let venues: [PlayViewData.Venue]

    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @ScaledMetric(relativeTo: .body) private var height = Constants.height

    var body: some View {
        Map(initialPosition: initialPosition, interactionModes: [.pan, .zoom]) {
            ForEach(venues) { venue in
                Annotation(venue.name, coordinate: venue.coordinate) {
                    Button {
                        navigation?.path.append(.tournament(id: venue.id))
                    } label: {
                        Image(systemName: Constants.pinSymbol)
                            .font(.caption)
                            .foregroundStyle(.themeOnAccent)
                            .padding(Constants.pinPadding)
                            .background(.tint, in: .circle)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(venue.name))
                }
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .frame(height: height)
        .clipShape(.rect(cornerRadius: Constants.cornerRadius))
    }

    private var initialPosition: MapCameraPosition {
        guard venues.count == 1, let venue = venues.first else { return .automatic }
        return .region(MKCoordinateRegion(
            center: venue.coordinate,
            latitudinalMeters: Constants.singleVenueSpan,
            longitudinalMeters: Constants.singleVenueSpan
        ))
    }
}
