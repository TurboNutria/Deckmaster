import AppIntents

/// A match result for Siri and Shortcuts. The raw values are the ones
/// `MatchResult` stores: saved shortcuts keep them, so they never change.
nonisolated enum MatchResultEntity: String, AppEnum {
    case win = "win"
    case loss = "loss"
    case tie = "tie"

    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Result")

    static let caseDisplayRepresentations: [MatchResultEntity: DisplayRepresentation] = [
        .win: "Win",
        .loss: "Loss",
        .tie: "Tie",
    ]

    var result: MatchResult {
        switch self {
        case .win: .win
        case .loss: .loss
        case .tie: .tie
        }
    }
}
