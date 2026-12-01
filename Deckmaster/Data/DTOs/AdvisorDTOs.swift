import FoundationModels

/// What the model fills in when explaining suggestions.
@Generable
nonisolated struct SuggestionExplanationsOutput {
    @Generable
    nonisolated struct Item {
        @Guide(description: "The suggestion's id, exactly as given")
        var id: String
        @Guide(description: "One short sentence on why it matters for this deck")
        var sentence: String
    }

    @Guide(description: "Every suggestion given, most important first")
    var items: [Item]
}

/// What the model fills in when advising on matchups.
@Generable
nonisolated struct MatchupAdviceOutput {
    @Generable
    nonisolated struct Tech {
        @Guide(description: "A card name copied exactly from the tech candidates")
        var name: String
        @Guide(description: "One sentence on which matchup it helps and how")
        var reason: String
    }

    @Guide(description: "Two or three sentences on how the deck is doing and what to work on")
    var summary: String
    @Guide(description: "Up to three tech candidates worth trying", .maximumCount(3))
    var techs: [Tech]
}
