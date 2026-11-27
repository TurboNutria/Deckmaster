import SwiftUI
import UIKit

struct CameraAccessDeniedView: View {
    private enum Constants {
        static let symbol = "camera.slash"
    }

    @Environment(\.openURL) private var openURL

    var body: some View {
        ContentUnavailableView {
            Label(.scannerCameraDeniedTitle, systemImage: Constants.symbol)
        } description: {
            Text(.scannerCameraDeniedDescription)
        } actions: {
            Button(.scannerOpenSettingsButton) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
        }
    }
}
