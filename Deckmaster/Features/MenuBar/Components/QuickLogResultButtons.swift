#if os(macOS)
import SwiftUI

/// Win, Loss and Tie: each saves the game as soon as it's clicked.
struct QuickLogResultButtons: View {
    let onLog: (MatchResult) -> Void

    var body: some View {
        HStack {
            ForEach(MatchResult.allCases, id: \.self) { result in
                Button(result.title) { onLog(result) }
                    .buttonStyle(QuickLogResultButtonStyle(tint: result.tint))
            }
        }
    }
}
#endif
