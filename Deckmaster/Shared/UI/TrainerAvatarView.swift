import SwiftUI

/// The trainer's photo or card in a circle, or a generic symbol.
struct TrainerAvatarView: View {
    let avatar: TrainerAvatar

    var body: some View {
        switch avatar {
        case .photo(let data):
            if let image = PlatformImage(data: data) {
                Image(platformImage: image)
                    .resizable()
                    .scaledToFill()
                    .clipShape(.circle)
            } else {
                TrainerAvatarSymbolView()
            }
        case .card(let id):
            CardAvatarView(cardID: id)
        case .none:
            TrainerAvatarSymbolView()
        }
    }
}
