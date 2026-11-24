import SwiftUI

struct RouteDestinationView: View {
    let route: Route

    var body: some View {
        switch route {
        case .set(let id):
            PlaceholderView(title: "Set", systemImage: "rectangle.stack", message: "Set \(id) arrives in step 6.")
        case .card(let id):
            PlaceholderView(title: "Card", systemImage: "rectangle.portrait", message: "Card \(id) arrives in step 6.")
        }
    }
}
