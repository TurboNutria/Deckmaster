import SwiftUI
import UIKit

/// The trainer's photo, or a generic symbol until there is one.
/// Choosing a card as avatar arrives with onboarding.
struct TrainerAvatarView: View {
    let photo: Data?

    var body: some View {
        if let photo, let image = UIImage(data: photo) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .clipShape(.circle)
        } else {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(.tint)
        }
    }
}
