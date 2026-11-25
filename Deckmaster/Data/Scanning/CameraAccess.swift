import AVFoundation

nonisolated enum CameraAccess {
    /// Asks the first time; afterwards returns what the person chose in Settings.
    static func request() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: true
        case .notDetermined: await AVCaptureDevice.requestAccess(for: .video)
        default: false
        }
    }
}
