import SwiftUI

struct TrainerAvatarSymbolView: View {
    private enum Constants {
        static let symbol = "person.crop.circle.fill"
    }

    var body: some View {
        Image(systemName: Constants.symbol)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.tint)
    }
}
