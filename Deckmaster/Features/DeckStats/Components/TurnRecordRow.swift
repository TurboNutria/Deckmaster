import SwiftUI

/// Games going first or second: "69% · 9–4".
struct TurnRecordRow: View {
    let title: LocalizedStringResource
    let record: WinLossRecord

    var body: some View {
        LabeledContent(title) {
            HStack {
                if let winRate = record.winRate {
                    Text(winRate, format: .wholePercent)
                }
                Text(record.scoreText)
                    .foregroundStyle(.secondary)
            }
            .monospacedDigit()
        }
    }
}
