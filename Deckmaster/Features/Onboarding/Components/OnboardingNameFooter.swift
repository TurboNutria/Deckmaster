import SwiftUI

/// Under the trainer name: a save error, the wait for iCloud, or a note that
/// the profile shown is one already saved.
struct OnboardingNameFooter: View {
    let saveError: LocalizedStringResource?
    let isCheckingICloud: Bool
    let isShowingSavedProfile: Bool

    var body: some View {
        if let saveError {
            Text(saveError).foregroundStyle(.red)
        } else if isCheckingICloud {
            Label {
                Text(.onboardingICloudCheckingFooter)
            } icon: {
                ProgressView()
            }
        } else if isShowingSavedProfile {
            Text(.onboardingSavedProfileFooter)
        }
    }
}
