#if os(macOS)
import SwiftUI

/// First or second, or neither when it wasn't noted.
struct QuickLogTurnPicker: View {
    @Binding var wentFirst: Bool?

    var body: some View {
        LabeledContent(.quickLogTurnLabel) {
            HStack {
                QuickLogChip(title: String(localized: .quickLogFirstOption), isSelected: wentFirst == true) {
                    wentFirst = wentFirst == true ? nil : true
                }
                QuickLogChip(title: String(localized: .quickLogSecondOption), isSelected: wentFirst == false) {
                    wentFirst = wentFirst == false ? nil : false
                }
            }
        }
    }
}
#endif
