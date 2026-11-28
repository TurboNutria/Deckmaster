/// A merge waiting for confirmation.
struct ArchetypeMerge: Identifiable {
    let source: ArchetypeChoice
    let target: ArchetypeChoice

    var id: String {
        source.id + target.id
    }
}
