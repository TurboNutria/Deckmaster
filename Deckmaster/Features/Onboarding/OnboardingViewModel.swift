import Foundation
import Observation

/// First launch: downloads the card index while the trainer picks a name.
@Observable
final class OnboardingViewModel {
    enum DownloadState: Equatable {
        case idle
        case downloading(fraction: Double)
        case ready
        case failed(LocalizedStringResource)

        static func == (lhs: DownloadState, rhs: DownloadState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.ready, .ready): true
            case let (.downloading(left), .downloading(right)): left == right
            case let (.failed(left), .failed(right)): left.key == right.key
            default: false
            }
        }
    }

    var name: String
    private(set) var avatar: TrainerAvatar
    private(set) var downloadState: DownloadState = .idle
    private(set) var isProcessingPhoto = false
    private(set) var saveError: LocalizedStringResource?

    private let downloadCatalog: DownloadCatalogUseCase
    private let saveProfile: SaveProfileUseCase
    private let prepareAvatarPhoto: PrepareAvatarPhotoUseCase
    private var downloadTask: Task<Void, Never>?

    init(
        downloadCatalog: DownloadCatalogUseCase,
        saveProfile: SaveProfileUseCase,
        prepareAvatarPhoto: PrepareAvatarPhotoUseCase = PrepareAvatarPhotoUseCase(),
        name: String = "",
        avatar: TrainerAvatar = .none
    ) {
        self.downloadCatalog = downloadCatalog
        self.saveProfile = saveProfile
        self.prepareAvatarPhoto = prepareAvatarPhoto
        self.name = name
        self.avatar = avatar
    }

    /// Onboarding downloads through the updater, so its run also counts as the last update.
    convenience init(dependencies: AppDependencies, name: String, avatar: TrainerAvatar) {
        self.init(
            downloadCatalog: DownloadCatalogUseCase(indexer: dependencies.catalogUpdater),
            saveProfile: SaveProfileUseCase(profiles: dependencies.profiles),
            name: name,
            avatar: avatar
        )
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canStart: Bool {
        downloadState == .ready && !trimmedName.isEmpty
    }

    func startDownload() {
        downloadTask?.cancel()
        downloadTask = Task { await download() }
    }

    func stopDownload() {
        downloadTask?.cancel()
        downloadTask = nil
    }

    func download() async {
        downloadState = .downloading(fraction: .zero)
        do {
            try await downloadCatalog.execute { @MainActor [weak self] progress in
                self?.downloadState = .downloading(fraction: progress.fraction)
            }
            downloadState = .ready
        } catch {
            downloadState = Task.isCancelled ? .idle : .failed(userMessage(for: error))
        }
    }

    func setPhoto(_ data: Data?) async {
        guard let data else {
            avatar = .none
            return
        }
        isProcessingPhoto = true
        if let prepared = await prepareAvatarPhoto.execute(data) {
            avatar = .photo(prepared)
        }
        isProcessingPhoto = false
    }

    /// Saves the profile. Returns whether onboarding is complete.
    @discardableResult
    func finish() -> Bool {
        guard canStart else { return false }
        do {
            try saveProfile.execute(name: trimmedName, avatar: avatar)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
