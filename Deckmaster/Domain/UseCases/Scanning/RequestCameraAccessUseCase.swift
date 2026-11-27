struct RequestCameraAccessUseCase {
    private let camera: any CameraAccessing

    init(camera: any CameraAccessing) {
        self.camera = camera
    }

    func execute() async -> Bool {
        await camera.requestAccess()
    }
}
