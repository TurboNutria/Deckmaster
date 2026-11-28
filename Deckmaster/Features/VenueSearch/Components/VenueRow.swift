import SwiftUI

struct VenueRow: View {
    private enum Constants {
        static let symbol = "mappin.circle.fill"
    }

    let venue: TournamentVenue

    var body: some View {
        Label {
            VStack(alignment: .leading) {
                Text(venue.name).foregroundStyle(Color.primary)
                if let city = venue.city {
                    Text(city)
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                }
            }
        } icon: {
            Image(systemName: Constants.symbol)
                .foregroundStyle(.tint)
        }
    }
}
