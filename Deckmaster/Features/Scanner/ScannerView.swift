// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI

/// Full screen camera. Cards are added from the tray, or automatically in continuous mode.
struct ScannerView: View {
    private enum Constants {
        static let statusTopPadding: CGFloat = 8
    }

    @State private var viewModel: ScannerViewModel
    @State private var isShowingReview = false
    @Environment(\.dismiss) private var dismiss

    init(viewModel: ScannerViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.isCameraAllowed {
                case true?:
                    DataScannerView { viewModel.recognized($0) }
                        .ignoresSafeArea()
                case false?:
                    CameraAccessDeniedView()
                case nil:
                    ProgressView()
                }
            }
            .overlay(alignment: .top) {
                if viewModel.isCameraAllowed == true {
                    ScanStatusView(status: viewModel.status)
                        .padding(.top, Constants.statusTopPadding)
                }
            }
            .safeAreaInset(edge: .bottom) {
                ScanTrayView(viewModel: viewModel) {
                    isShowingReview = true
                }
            }
            .navigationTitle(.scannerRootTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Toggle(.scannerContinuousToggle, isOn: $viewModel.isContinuous)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) { dismiss() }
                }
            }
            .sheet(isPresented: $isShowingReview) {
                ScanSessionReviewView(viewModel: viewModel)
            }
        }
        .task { await viewModel.checkCameraAccess() }
        .onDisappear { viewModel.stop() }
    }
}
#endif
