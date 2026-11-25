import DeckmasterDomain
import Foundation

/// A card recognised by the scanner, with what the tray and the collection need.
nonisolated struct ScanMatch: Equatable, Sendable {
    let card: CollectibleCard
    /// Set code and number were read: one reading is enough.
    /// Otherwise the number and name agreed, and a second reading confirms it.
    let isExact: Bool
}
