import SwiftUI

/// Opens the card picker for the avatar. Pushes on iOS. The Mac's Settings
/// window has no stack to push on, so it's a sheet there.
struct AvatarCardLink: View {
    private enum Constants {
        static let symbol = "rectangle.portrait"
    }

    let selectedCardID: String?
    let onChoose: (String) -> Void

    #if os(macOS)
    @State private var isChoosing = false
    #endif

    var body: some View {
        #if os(macOS)
        Button(.profileUseCardLink, systemImage: Constants.symbol) { isChoosing = true }
            .sheet(isPresented: $isChoosing) {
                NavigationStack {
                    picker
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(.commonCancelButton) { isChoosing = false }
                            }
                        }
                }
                .sheetFrame()
            }
        #else
        NavigationLink {
            picker
        } label: {
            Label(.profileUseCardLink, systemImage: Constants.symbol)
        }
        #endif
    }

    private var picker: some View {
        AvatarCardPickerView(selectedCardID: selectedCardID, onChoose: onChoose)
    }
}
