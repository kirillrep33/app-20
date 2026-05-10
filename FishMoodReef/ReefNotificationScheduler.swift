import Foundation
import UserNotifications


final class ReefNotificationScheduler {
    static let shared = ReefNotificationScheduler()

    private let center = UNUserNotificationCenter.current()

    private let dailyMoodId = "fishMoodReef.notify.dailyMood"
    private let weeklyResetId = "fishMoodReef.notify.weeklyReset"
    private let meditationId = "fishMoodReef.notify.meditation"
    private let streakId = "fishMoodReef.notify.streak"

    private init() {}

    func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                completion?(granted)
            }
        }
    }

    /// Requests permission only while status is `.notDetermined` (e.g. user enabled a toggle in Settings).
    func requestAuthorizationIfNotDetermined(completion: ((Bool) -> Void)? = nil) {
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .notDetermined:
                self.requestAuthorization(completion: completion)
            case .authorized, .provisional, .ephemeral:
                DispatchQueue.main.async { completion?(true) }
            case .denied:
                DispatchQueue.main.async { completion?(false) }
            @unknown default:
                DispatchQueue.main.async { completion?(false) }
            }
        }
    }

    func refreshAuthorizationStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus)
            }
        }
    }

    /// Removes all notification types owned by this app feature set.
    func cancelAllReefNotificationRequests() {
        center.removePendingNotificationRequests(withIdentifiers: [
            dailyMoodId,
            weeklyResetId,
            meditationId,
            streakId
        ])
    }

    /// Re-reads saved prefs and schedules pending notifications when authorized.
    func rescheduleFromSavedPrefs() {
        let prefs = NotificationPrefsStorage.load()
        cancelAllReefNotificationRequests()

        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
                || settings.authorizationStatus == .ephemeral
            else { return }

            if prefs.dailyOn {
                self.scheduleDaily(
                    identifier: self.dailyMoodId,
                    hour: prefs.reminderHour,
                    minute: prefs.reminderMinute,
                    title: "Fish Mood Reef",
                    body: "How is your reef today? Tap to log today’s mood."
                )
            }

            if prefs.weeklyOn {
                self.scheduleWeeklyMonday(
                    identifier: self.weeklyResetId,
                    hour: 9,
                    minute: 0,
                    title: "Fish Mood Reef",
                    body: "Your aquarium was refreshed. What mood will you log today?"
                )
            }

            if prefs.meditationOn {
                self.scheduleDaily(
                    identifier: self.meditationId,
                    hour: 13,
                    minute: 0,
                    title: "Fish Mood Reef",
                    body: "Take a quiet breath with your reef — open Meditation when you’re ready."
                )
            }

            if prefs.streakOn {
                self.scheduleDaily(
                    identifier: self.streakId,
                    hour: 20,
                    minute: 30,
                    title: "Fish Mood Reef",
                    body: "Keep your logging streak alive — one tap to settle a fish in your reef."
                )
            }
        }
    }

    // MARK: - Legacy entry points

    func scheduleWeeklyAquariumReminders() {
        rescheduleFromSavedPrefs()
    }

    func cancelWeeklyAquariumReminders() {
        cancelAllReefNotificationRequests()
    }

    // MARK: - Private

    private func scheduleDaily(
        identifier: String,
        hour: Int,
        minute: Int,
        title: String,
        body: String
    ) {
        var dc = DateComponents()
        dc.hour = hour
        dc.minute = minute

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request, withCompletionHandler: nil)
    }

    private func scheduleWeeklyMonday(
        identifier: String,
        hour: Int,
        minute: Int,
        title: String,
        body: String
    ) {
        var dc = DateComponents()
        dc.weekday = 2
        dc.hour = hour
        dc.minute = minute

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request, withCompletionHandler: nil)
    }
}
