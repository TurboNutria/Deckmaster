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

    private let indexer: any CatalogIndexing
    private let profiles: any ProfileRepository
    private var downloadTask: Task<Void, Never>?

    init(indexer: any CatalogIndexing, profiles: any ProfileRepository, name: String = "", avatar: TrainerAvatar = .none) {
        self.indexer = indexer
        self.profiles = profiles
        self.name = name
        self.avatar = avatar
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canStart: Bool {
        downloadState == .ready && !trimmedName.isEmpty
    }

    func startDownload() {
        downloadTask?.cancel()
        downloadTask = Task { await downloadCatalog() }
    }

    func stopDownload() {
        downloadTask?.cancel()
        downloadTask = nil
    }

    func downloadCatalog() async {
        downloadState = .downloading(fraction: 0)
        do {
            try await indexer.indexCatalog { @MainActor [weak self] progress in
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
        if let prepared = await AvatarPhoto.prepare(data) {
            avatar = .photo(prepared)
        }
        isProcessingPhoto = false
    }

    /// Saves the profile. Returns whether onboarding is complete.
    @discardableResult
    func finish() -> Bool {
        guard canStart else { return false }
        do {
            try profiles.saveProfile(name: trimmedName, avatar: avatar)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
