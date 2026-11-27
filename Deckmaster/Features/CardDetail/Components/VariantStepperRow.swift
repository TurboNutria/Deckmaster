import SwiftUI

struct VariantStepperRow: View {
    private enum Constants {
        static let quantityRange = 0...999
    }

    let variant: CardVariant
    let quantity: Int
    let onChange: @MainActor (Int) -> Void

    var body: some View {
        Stepper(value: Binding(get: { quantity }, set: { onChange($0) }), in: Constants.quantityRange) {
            LabeledContent {
                Text(quantity, format: .number)
                    .monospacedDigit()
            } label: {
                Text(variant.displayName)
            }
        }
    }
}
