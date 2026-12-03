#if os(macOS)
import SwiftUI

/// Win, Loss and Tie: each saves the game as soon as it's clicked.
struct QuickLogResultButtons: View {
    let onLog: (MatchResult) -> Void

    var body: some View {
        HStack {
            ForEach(MatchResult.allCases, id: \.self) { result in
                Button {
                    onLog(result)
                } label: {
                    Text(result.title)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(tint(for: result))
            }
        }
        .controlSize(.extraLarge)
    }

    private func tint(for result: MatchResult) -> Color {
        switch result {
        case .win: .green
        case .loss: .red
        case .tie: .gray
        }
    }
}
#endif
