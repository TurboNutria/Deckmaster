nonisolated protocol CameraAccessing: Sendable {
    /// Asks the first time; afterwards returns what the person chose in Settings.
    func requestAccess() async -> Bool
}

extension CameraAccess: CameraAccessing {}
