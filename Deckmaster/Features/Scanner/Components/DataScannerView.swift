// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import OSLog
import SwiftUI
import VisionKit

/// VisionKit's live text scanner. Reports every line of text in view on each change.
struct DataScannerView: UIViewControllerRepresentable {
    fileprivate enum Constants {
        /// How long to wait for the scanner's view to reach a window before starting anyway.
        static let windowChecks = 40
        static let windowCheckInterval: Duration = .milliseconds(50)
        /// The languages cards are printed in outside Japan and Asia. Without them
        /// the scanner only expects the device's languages and garbles accents.
        static let cardLanguages = ["en", "es", "fr", "de", "it", "pt"]
    }

    let onRecognize: @MainActor ([String]) -> Void

    /// False on the simulator and on Mac.
    static var isSupported: Bool {
        DataScannerViewController.isSupported
    }

    private static var recognitionLanguages: [String] {
        // Supported identifiers carry a region ("es-ES"), which varies by release.
        DataScannerViewController.supportedTextRecognitionLanguages.filter { identifier in
            Locale.Language(identifier: identifier).languageCode.map { Constants.cardLanguages.contains($0.identifier) } ?? false
        }
    }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.text(languages: Self.recognitionLanguages)],
            qualityLevel: .accurate,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: false,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: false,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ scanner: DataScannerViewController, context: Context) {
        context.coordinator.onRecognize = onRecognize
        context.coordinator.startWhenVisible(scanner)
    }

    static func dismantleUIViewController(_ scanner: DataScannerViewController, coordinator: Coordinator) {
        scanner.stopScanning()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onRecognize: onRecognize)
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        var onRecognize: @MainActor ([String]) -> Void

        private var isStarting = false

        init(onRecognize: @escaping @MainActor ([String]) -> Void) {
            self.onRecognize = onRecognize
        }

        /// Scanning only starts once the scanner's view is in a window, which
        /// SwiftUI does not guarantee yet when it first updates the controller.
        func startWhenVisible(_ scanner: DataScannerViewController) {
            guard !scanner.isScanning, !isStarting else { return }
            isStarting = true
            Task {
                for _ in 0..<Constants.windowChecks where scanner.view.window == nil {
                    try? await Task.sleep(for: Constants.windowCheckInterval)
                }
                do {
                    try scanner.startScanning()
                    Logger.scanner.info("Scanning started")
                } catch {
                    Logger.scanner.error("Could not start scanning: \(String(describing: error), privacy: .public)")
                }
                isStarting = false
            }
        }

        func dataScanner(_ dataScanner: DataScannerViewController, becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable) {
            Logger.scanner.error("Scanner became unavailable: \(String(describing: error), privacy: .public)")
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            report(allItems)
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didUpdate updatedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            report(allItems)
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didRemove removedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            report(allItems)
        }

        private func report(_ items: [RecognizedItem]) {
            let lines = items.flatMap { item -> [String] in
                guard case .text(let text) = item else { return [] }
                return text.transcript.components(separatedBy: .newlines)
            }
            onRecognize(lines)
        }
    }
}
#endif
