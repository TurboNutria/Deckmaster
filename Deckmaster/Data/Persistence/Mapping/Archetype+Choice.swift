extension CustomArchetype {
    var choice: ArchetypeChoice {
        ArchetypeChoice(id: archetypeID, name: name, iconCardID: iconCardID)
    }
}

extension CachedArchetype {
    func choice(in format: GameFormat) -> ArchetypeChoice {
        ArchetypeChoice(id: archetypeID, name: name, playerCount: playerCount(in: format))
    }
}
