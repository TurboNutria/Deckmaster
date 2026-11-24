import SwiftUI

struct TrainerAvatarSymbolView: View {
    var body: some View {
        Image(systemName: "person.crop.circle.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(.tint)
    }
}
