import SwiftUI

/// Full screen camera. Cards are added from the tray, or automatically in continuous mode.
struct ScannerView: View {
    @State private var viewModel: ScannerViewModel
    @State private var isCameraAllowed: Bool?
    @State private var isShowingReview = false
    @Environment(\.dismiss) private var dismiss

    init(viewModel: ScannerViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                switch isCameraAllowed {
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
                if isCameraAllowed == true {
                    ScanStatusView(status: viewModel.status)
                        .padding(.top, 8)
                }
            }
            .safeAreaInset(edge: .bottom) {
                ScanTrayView(viewModel: viewModel) {
                    isShowingReview = true
                }
            }
            .navigationTitle("Scan cards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Toggle("Continuous", isOn: $viewModel.isContinuous)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $isShowingReview) {
                ScanSessionReviewView(viewModel: viewModel)
            }
        }
        .task { isCameraAllowed = await CameraAccess.request() }
        .onDisappear { viewModel.stop() }
    }
}
