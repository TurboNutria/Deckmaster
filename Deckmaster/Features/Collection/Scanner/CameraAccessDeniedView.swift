import SwiftUI
import UIKit

struct CameraAccessDeniedView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        ContentUnavailableView {
            Label("Camera access is off", systemImage: "camera.slash")
        } description: {
            Text("Allow camera access in Settings to scan cards. You can also add cards from search.")
        } actions: {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
        }
    }
}
