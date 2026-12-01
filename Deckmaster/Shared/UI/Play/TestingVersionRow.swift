import SwiftUI

/// A deck version's win rate, once there are enough matches to mean
/// something, then its record in mono, as matchups read.
struct TestingVersionRow: View {
    let version: TestingVersionRecord

    var body: some View {
        HStack {
            Text(version.versionTitle)
                .foregroundStyle(version.versionNumber == nil ? .secondary : .primary)
            Spacer()
            if version.showsWinRate, let winRate = version.record.winRate {
                Text(winRate, format: .wholePercent)
                    .monospacedDigit()
            }
            Text(version.record.recordText)
                .monospaced()
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
