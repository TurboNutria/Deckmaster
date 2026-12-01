import AppIntents

/// An opponent archetype: a Limitless one or one of the trainer's own.
struct ArchetypeEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Archetype")
    static let defaultQuery = ArchetypeEntityQuery()

    /// The Limitless id ("dragapult-ex") or the custom one ("custom-…").
    let id: String

    @Property(title: "Name")
    var name: String

    init(_ choice: ArchetypeChoice) {
        id = choice.id
        name = choice.name
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    var choice: ArchetypeChoice {
        ArchetypeChoice(id: id, name: name)
    }
}
