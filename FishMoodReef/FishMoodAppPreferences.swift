import Foundation

enum FishMoodAppearancePreference: String, CaseIterable, Codable {
    case system
    case light
    case dark

    static let userDefaultsKey = "fishMoodReef.appearancePreference.v1"
}

extension FishMoodAppearancePreference {
    var title: String {
        switch self {
        case .system: return "Match System"
        case .light: return "Light Reef"
        case .dark: return "Deep Water"
        }
    }
}

struct NotificationPrefsSnapshot: Codable {
    var dailyOn: Bool
    var weeklyOn: Bool
    var meditationOn: Bool
    var streakOn: Bool
    var reminderHour: Int
    var reminderMinute: Int
}

enum FishMoodLaunchFlags {
    /// After the first in-app notification permission prompt (whether granted or denied).
    static let didPromptNotificationPermissionKey = "fishMoodReef.didPromptNotificationPermission.v1"
}

enum FishMoodOnboardingFlags {
    static let completedKey = "fishMoodReef.onboardingCompleted.v1"
}

enum NotificationPrefsStorage {
    static let key = "fishMoodReef.notificationPrefs.v1"

    static func load() -> NotificationPrefsSnapshot {
        guard let data = UserDefaults.standard.data(forKey: key),
              let snap = try? JSONDecoder().decode(NotificationPrefsSnapshot.self, from: data)
        else {
            return NotificationPrefsSnapshot(
                dailyOn: true,
                weeklyOn: true,
                meditationOn: false,
                streakOn: true,
                reminderHour: 20,
                reminderMinute: 0
            )
        }
        return snap
    }

    static func save(_ snap: NotificationPrefsSnapshot) {
        guard let data = try? JSONEncoder().encode(snap) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func exportData() -> Data? {
        try? JSONEncoder().encode(load())
    }
}


struct FishMoodAppSettingsExport: Codable {
    var appearance: String
    var aquariumWeekCursor: Double?
    var archivedWeekSummariesCount: Int
    var notificationPrefs: NotificationPrefsSnapshot?

    static func encodedCurrentBundle(archivedWeekCount: Int, weekCursor: Double?) -> Data? {
        let appearance = UserDefaults.standard.string(forKey: FishMoodAppearancePreference.userDefaultsKey)
            ?? FishMoodAppearancePreference.system.rawValue
        let payload = FishMoodAppSettingsExport(
            appearance: appearance,
            aquariumWeekCursor: weekCursor,
            archivedWeekSummariesCount: archivedWeekCount,
            notificationPrefs: NotificationPrefsStorage.load()
        )
        return try? JSONEncoder().encode(payload)
    }
}
