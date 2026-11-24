import SwiftUI

struct FeatureButton: View {
    let isFeatured: Bool
    let isEnabled: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        Button {
            onChange(!isFeatured)
        } label: {
            if isFeatured {
                Label("Remove from featured", systemImage: "star.fill")
            } else {
                Label("Feature", systemImage: "star")
            }
        }
        .disabled(!isEnabled)
    }
}
