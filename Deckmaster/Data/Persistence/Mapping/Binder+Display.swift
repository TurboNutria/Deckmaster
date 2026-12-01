import Foundation
import SwiftData

extension Binder {
    private enum Constants {
        static let coverLimit = 4
    }

    /// False once deleted, here or on another device. Reading a deleted
    /// model's properties traps, and a page can render it once more before
    /// its query drops it.
    var isAlive: Bool {
        !isDeleted && modelContext != nil
    }

    /// In binder order, once each: iCloud can bring the same card twice.
    var uniqueCardIDs: [String] {
        var seen = Set<String>()
        return orderedCards.map(\.cardID).filter { seen.insert($0).inserted }
    }

    /// The chosen cover, or the first cards while none is chosen.
    var displayedCoverCardIDs: [String] {
        coverCardIDs.isEmpty ? Array(uniqueCardIDs.prefix(Constants.coverLimit)) : coverCardIDs
    }
}
