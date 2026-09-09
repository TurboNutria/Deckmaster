import Foundation
import SwiftData

/// A tournament the user played, plotted as a pin on the tournaments map.
@Model
final class Tournament {
    #Index<Tournament>([\.date])

    var name: String = ""
    var date: Date = Date.now

    var city: String?
    var latitude: Double?
    var longitude: Double?

    var wins: Int = 0
    var losses: Int = 0

    /// Final standing, when known. Shown in the tournament list cell.
    var placement: Int?

    /// The deck played. Optional: CloudKit requires optional relationships, and
    /// a tournament outlives the deck it was played with.
    var deck: Deck?

    /// Only tournaments with both coordinates can be pinned on the map.
    var hasCoordinates: Bool {
        latitude != nil && longitude != nil
    }

    init(
        name: String,
        date: Date = .now,
        city: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        wins: Int = 0,
        losses: Int = 0,
        placement: Int? = nil,
        deck: Deck? = nil
    ) {
        self.name = name
        self.date = date
        self.city = city
        self.latitude = latitude
        self.longitude = longitude
        self.wins = wins
        self.losses = losses
        self.placement = placement
        self.deck = deck
    }
}
