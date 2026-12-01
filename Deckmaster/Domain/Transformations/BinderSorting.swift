import Foundation

/// "Sort by set and number": oldest set first, then collector number as
/// printed, so "TG05" follows "195" and "2" comes before "10".
nonisolated enum BinderSorting {
    static func bySetAndNumber(_ slots: [BinderSlot], releaseDates: [String: Date]) -> [BinderSlot] {
        slots.sorted { lhs, rhs in
            if lhs.setID != rhs.setID {
                let left = releaseDates[lhs.setID] ?? .distantFuture
                let right = releaseDates[rhs.setID] ?? .distantFuture
                return left != right ? left < right : lhs.setID < rhs.setID
            }
            let left = lhs.number
            let right = rhs.number
            if left.prefix != right.prefix { return left.prefix < right.prefix }
            if left.value != right.value { return (left.value ?? .max) < (right.value ?? .max) }
            return left.suffix < right.suffix
        }
    }
}
