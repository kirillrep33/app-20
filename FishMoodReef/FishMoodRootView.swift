import SwiftUI

struct FishMoodRootView: View {
    @AppStorage(FishMoodAppearancePreference.userDefaultsKey)
    private var appearanceRaw = FishMoodAppearancePreference.system.rawValue

    @AppStorage(FishMoodOnboardingFlags.completedKey)
    private var hasCompletedOnboarding = false

    private var resolvedScheme: ColorScheme? {
        switch FishMoodAppearancePreference(rawValue: appearanceRaw) ?? .system {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabShellView()
            } else {
                OnboardingScreensView {
                    hasCompletedOnboarding = true
                }
            }
        }
        .preferredColorScheme(resolvedScheme)
        .onAppear {
            ReefUISounds.shared.prepareButtonSoundIfNeeded()
        }
    }
}
