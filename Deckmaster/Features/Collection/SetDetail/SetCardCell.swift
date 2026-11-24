import SwiftUI

struct SetCardCell: View {
    let item: SetDetailViewData.Item

    var body: some View {
        VStack(spacing: 4) {
            CardThumbnailView(imageBaseURL: item.imageBaseURL, quantity: item.quantity)
            Text(item.printedNumber)
                .font(.caption2)
                .foregroundStyle(item.quantity > 0 ? .primary : .secondary)
                .monospacedDigit()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(item.name))
        .accessibilityValue(accessibilityValue)
    }

    private var accessibilityValue: Text {
        item.quantity > 0
            ? Text("\(item.printedNumber), owned \(item.quantity)")
            : Text("\(item.printedNumber), not owned")
    }
}
