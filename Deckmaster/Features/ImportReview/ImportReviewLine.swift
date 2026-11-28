/// A resolved line as the review lists it. The id keeps two identical
/// lines apart.
struct ImportReviewLine: Identifiable, Hashable {
    let id: Int
    let resolved: ResolvedDeckLine

    var needsALook: Bool {
        resolved.match != .exact
    }
}
