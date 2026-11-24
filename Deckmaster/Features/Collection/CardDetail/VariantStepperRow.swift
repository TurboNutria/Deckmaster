import DeckmasterDomain
import SwiftUI

struct VariantStepperRow: View {
    let variant: CardVariant
    let quantity: Int
    let onChange: @MainActor (Int) -> Void

    var body: some View {
        Stepper(value: Binding(get: { quantity }, set: { onChange($0) }), in: 0...999) {
            LabeledContent {
                Text(quantity, format: .number)
                    .monospacedDigit()
            } label: {
                Text(variant.displayName)
            }
        }
    }
}
