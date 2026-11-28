import Foundation

extension Tournament {
    /// "2nd of 32", "2nd", or nil before a placing is known.
    var placingText: String? {
        guard let placing else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        let ordinal = formatter.string(from: NSNumber(value: placing)) ?? String(placing)
        guard let playerCount else { return ordinal }
        return String(localized: .tournamentPlacingOfLabel(ordinal, playerCount))
    }

    /// "Card Hub, Madrid".
    var venueText: String? {
        guard let venueName else { return city }
        guard let city, !venueName.localizedStandardContains(city) else { return venueName }
        return String(localized: .tournamentVenueLabel(venueName, city))
    }
}
