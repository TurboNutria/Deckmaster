@testable import Deckmaster

nonisolated final class FakeCameraAccess: CameraAccessing {
    let isAllowed = LockedBox(true)

    func requestAccess() async -> Bool {
        isAllowed.value
    }
}
