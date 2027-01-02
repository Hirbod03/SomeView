import SwiftUI
import UserNotifications

/// Keeps the one reminder up to date with the learner's progress, and opens Practice
/// when someone taps it.
final class Reminders: NSObject, UNUserNotificationCenterDelegate {
    static let shared = Reminders()
    static let isOnKey = "remindsToReview"
    static let timeKey = "reminderTime"
    private static let id = "review"

    private let center = UNUserNotificationCenter.current()

    /// Has to happen before the app has finished launching, or it misses the tap that opened it.
    func start() { center.delegate = self }

    /// Replaces the reminder. Call it when the app is left or a setting changes.
    func update(for progress: ProgressStore) {
        center.removePendingNotificationRequests(withIdentifiers: [Self.id])
        let defaults = UserDefaults.standard
        let time = defaults.object(forKey: Self.timeKey) == nil
            ? ReviewReminder.standardTime : defaults.integer(forKey: Self.timeKey)
        guard defaults.bool(forKey: Self.isOnKey),
              let reminder = ReviewReminder(for: progress, at: time, after: .now) else { return }

        let content = UNMutableNotificationContent()
        content.title = "Time to review"
        content.body = reminder.text
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        center.add(UNNotificationRequest(identifier: Self.id, content: content, trigger: trigger))
    }

    /// Takes away a reminder that has been shown, because the app is open now.
    func clearDelivered() {
        center.removeDeliveredNotifications(withIdentifiers: [Self.id])
    }

    /// Asks only the first time. After that, iOS answers with what was chosen then.
    func askPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func isDenied() async -> Bool {
        await center.notificationSettings().authorizationStatus == .denied
    }

    /// Not the async version of this method. That one finishes on another thread, and UIKit
    /// then crashes the app, because it has to be told on the main thread.
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        DispatchQueue.main.async {
            // The tabs follow this setting.
            UserDefaults.standard.set(RootView.Tab.practice.rawValue, forKey: RootView.tabKey)
            completionHandler()
        }
    }
}

/// Turns the reminder on, and sets its time.
struct ReminderSection: View {
    @Environment(ProgressStore.self) private var progress
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @AppStorage(Reminders.isOnKey) private var isOn = false
    @AppStorage(Reminders.timeKey) private var time = ReviewReminder.standardTime
    /// Whether notifications are turned off for the app in iOS.
    @State private var isDenied = false

    private var date: Binding<Date> {
        Binding {
            ReviewReminder.date(at: time, on: .now) ?? .now
        } set: {
            time = ReviewReminder.time(of: $0)
        }
    }

    var body: some View {
        Section {
            Toggle("Remind me to review", isOn: $isOn)
            if isOn {
                DatePicker("Time", selection: date, displayedComponents: .hourAndMinute)
            }
            if isDenied {
                Button("Allow notifications in Settings") {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                }
            }
        } header: {
            Text("Practice")
        } footer: {
            Text(isDenied
                 ? "Notifications are turned off for SomeView, so it can't remind you."
                 : "You get one notification on the day that questions come back, and no more until you've opened the app again.")
        }
        .listRowBackground(Color.surface)
        .onChange(of: isOn) { _, isOn in
            Task {
                if isOn, await !Reminders.shared.askPermission() { self.isOn = false }
                isDenied = await Reminders.shared.isDenied()
                Reminders.shared.update(for: progress)
            }
        }
        .onChange(of: time) { Reminders.shared.update(for: progress) }
        // Someone may come back from the Settings app, where they've changed it.
        .task(id: scenePhase) { isDenied = await Reminders.shared.isDenied() }
    }
}
