import SwiftUI

nonisolated extension MatchResult {
    /// "Win".
    var title: LocalizedStringResource {
        switch self {
        case .win: .matchResultWinLabel
        case .loss: .matchResultLossLabel
        case .tie: .matchResultTieLabel
        }
    }

    /// "W", so a result is never told by color alone.
    var letter: LocalizedStringResource {
        switch self {
        case .win: .matchResultWinLetter
        case .loss: .matchResultLossLetter
        case .tie: .matchResultTieLetter
        }
    }

    var tint: Color {
        switch self {
        case .win: .green
        case .loss: .red
        case .tie: .gray
        }
    }
}
