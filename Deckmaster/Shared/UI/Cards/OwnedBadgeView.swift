import SwiftUI

struct OwnedBadgeView: View {
    let quantity: Int

    var body: some View {
        Text("×\(quantity)")
            .font(.caption2.bold())
            .monospacedDigit()
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(.thinMaterial, in: .capsule)
    }
}
