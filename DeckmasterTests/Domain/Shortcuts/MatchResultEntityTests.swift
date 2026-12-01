import Testing
@testable import Deckmaster

/// Saved shortcuts keep the raw values, so they must match what matches store.
struct MatchResultEntityTests {
    @Test func rawValuesAreTheStoredOnes() {
        for result in MatchResult.allCases {
            #expect(MatchResultEntity(rawValue: result.rawValue)?.result == result)
        }
        #expect(MatchResultEntity.allCases.count == MatchResult.allCases.count)
    }
}
