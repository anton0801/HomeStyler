import SwiftUI
import UserNotifications

class AppState: ObservableObject {
    @AppStorage("appTheme") var theme: AppTheme = .system {
        willSet { objectWillChange.send() }
    }
    @AppStorage("currency") var currency: String = "USD" {
        willSet { objectWillChange.send() }
    }
    @AppStorage("unitSystem") var unitSystem: UnitSystem = .metric {
        willSet { objectWillChange.send() }
    }
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = false {
        willSet { objectWillChange.send() }
    }
    @AppStorage("budgetAlerts") var budgetAlerts: Bool = true {
        willSet { objectWillChange.send() }
    }
    @AppStorage("reminderDays") var reminderDays: Int = 7 {
        willSet { objectWillChange.send() }
    }

    var colorScheme: ColorScheme? {
        switch theme {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }

    var currencySymbol: String {
        switch currency {
        case "USD": return "$"
        case "EUR": return "€"
        case "GBP": return "£"
        case "RUB": return "₽"
        case "JPY": return "¥"
        default: return "$"
        }
    }

    var unitLabel: String {
        unitSystem == .metric ? "m" : "ft"
    }

    func requestNotificationPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    func scheduleWeeklyReminder() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        guard notificationsEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "Home Styler"
        content.body = "Check your interior planning progress and update your project!"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.weekday = 2
        dateComponents.hour = 10

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "weeklyReminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}

enum AppTheme: String, CaseIterable, Codable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"

    var icon: String {
        switch self {
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        case .system: return "circle.lefthalf.filled"
        }
    }
}

enum UnitSystem: String, CaseIterable, Codable {
    case metric = "Metric (m, cm)"
    case imperial = "Imperial (ft, in)"
}
