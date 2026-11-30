import Foundation
import UserNotifications

/// Sends the smart alerts. Each alert fires once, then re-arms when the situation changes.
final class Notifier {
    private var firedLow = false
    private var firedLimit = false
    private var firedFull = false
    private var firedHot = false

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func evaluate(_ s: BatterySnapshot, previous: BatterySnapshot?, estimate: BatteryMonitor.Estimate?) {
        if let previous, previous.isPluggedIn != s.isPluggedIn {
            firedLow = false
            firedLimit = false
            firedFull = false
        }

        if !s.isPluggedIn, Prefs.lowAlert, s.percent <= Prefs.lowThreshold, !firedLow {
            firedLow = true
            let left = estimate.map { " About \(Fmt.minutes($0.minutes)) left." } ?? ""
            send(id: "low", title: "Battery low: \(s.percent)%", body: "Time to plug in.\(left)")
        }

        if s.isPluggedIn, Prefs.limitAlert, Prefs.chargeLimit < 100, s.percent >= Prefs.chargeLimit, !firedLimit {
            firedLimit = true
            send(id: "limit", title: "Charged to \(s.percent)%",
                 body: "You can unplug now. Keeping the battery between 20% and \(Prefs.chargeLimit)% helps it last longer.")
        }

        if s.isPluggedIn, Prefs.fullAlert, s.isFullyCharged || s.percent >= 100, !firedFull {
            firedFull = true
            send(id: "full", title: "Battery fully charged", body: "Your Mac is at 100%.")
        }

        if let t = s.temperatureC, Prefs.tempAlert {
            if t >= Prefs.tempThreshold, !firedHot {
                firedHot = true
                send(id: "hot", title: "Battery is hot: \(Int(t))°C",
                     body: "Heat wears batteries out faster. Try closing heavy apps or moving your Mac off soft surfaces.")
            } else if t < Prefs.tempThreshold - 3 {
                firedHot = false
            }
        }
    }

    func send(id: String, title: String, body: String) {
        Notifier.post(id: id, title: title, body: body)
    }

    /// Shows a notification, unless the user turned Voltwise notifications off in Settings.
    static func post(id: String, title: String, body: String, category: String? = nil) {
        guard Prefs.notificationsOn else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        if let category { content.categoryIdentifier = category }
        content.sound = .default
        let request = UNNotificationRequest(identifier: id, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}

// MARK: - Update notifications with an "Update now" button

extension Notifier {
    static let updateCategory = "update"
    static let updateNowAction = "updateNow"
    private static let handler = NotificationHandler()

    /// Call once at launch: adds the "Update now" button and shows banners even while Voltwise is open.
    static func setUp() {
        let center = UNUserNotificationCenter.current()
        let action = UNNotificationAction(identifier: updateNowAction, title: "Update now", options: [])
        center.setNotificationCategories([
            UNNotificationCategory(identifier: updateCategory, actions: [action], intentIdentifiers: [], options: [])
        ])
        center.delegate = handler
    }
}

final class NotificationHandler: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let isUpdate = response.notification.request.content.categoryIdentifier == Notifier.updateCategory
        if isUpdate && (response.actionIdentifier == Notifier.updateNowAction
                        || response.actionIdentifier == UNNotificationDefaultActionIdentifier) {
            DispatchQueue.main.async { Updater.shared.update() }
        }
        completionHandler()
    }
}
