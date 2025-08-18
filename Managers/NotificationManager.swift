import Foundation
import UserNotifications
import SwiftUI

class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()
    
    @Published var notificationsEnabled = false
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    override init() {
        super.init()
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorization
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.notificationsEnabled = granted
                self.checkAuthorizationStatus()
                
                if granted {
                    self.registerForPushNotifications()
                }
            }
            
            if let error = error {
                print("Error requesting notifications authorization: \(error)")
            }
        }
    }
    
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.authorizationStatus = settings.authorizationStatus
                self.notificationsEnabled = settings.authorizationStatus == .authorized
            }
        }
    }
    
    private func registerForPushNotifications() {
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
    
    // MARK: - Schedule Notifications
    func scheduleMealReminder(for meal: Meal, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Time to cook!"
        content.body = "Don't forget to prepare \(meal.name) for tonight's dinner"
        content.sound = .default
        content.categoryIdentifier = "MEAL_REMINDER"
        content.userInfo = ["mealId": meal.id.uuidString]
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "meal-\(meal.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    func scheduleWeeklyPlanningReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Plan your meals!"
        content.body = "It's time to plan this week's meals with your partner"
        content.sound = .default
        content.categoryIdentifier = "WEEKLY_PLANNING"
        
        // Schedule for Sunday at 10 AM
        var dateComponents = DateComponents()
        dateComponents.weekday = 1 // Sunday
        dateComponents.hour = 10
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "weekly-planning",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling weekly reminder: \(error)")
            }
        }
    }
    
    func schedulePartnerVoteReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Your partner voted!"
        content.body = "Check out the meals your partner liked and find matches"
        content.sound = .default
        content.categoryIdentifier = "PARTNER_VOTE"
        
        // This would be triggered by a server event in production
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "partner-vote-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling partner vote reminder: \(error)")
            }
        }
    }
    
    // MARK: - Cancel Notifications
    func cancelMealReminder(for mealId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["meal-\(mealId.uuidString)"]
        )
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Notification Actions
    func setupNotificationCategories() {
        // Meal reminder actions
        let viewAction = UNNotificationAction(
            identifier: "VIEW_MEAL",
            title: "View Recipe",
            options: .foreground
        )
        
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE_MEAL",
            title: "Remind in 30 min",
            options: []
        )
        
        let mealCategory = UNNotificationCategory(
            identifier: "MEAL_REMINDER",
            actions: [viewAction, snoozeAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Weekly planning actions
        let planNowAction = UNNotificationAction(
            identifier: "PLAN_NOW",
            title: "Plan Now",
            options: .foreground
        )
        
        let remindLaterAction = UNNotificationAction(
            identifier: "REMIND_LATER",
            title: "Remind Tonight",
            options: []
        )
        
        let planningCategory = UNNotificationCategory(
            identifier: "WEEKLY_PLANNING",
            actions: [planNowAction, remindLaterAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Partner vote actions
        let checkNowAction = UNNotificationAction(
            identifier: "CHECK_VOTES",
            title: "Check Now",
            options: .foreground
        )
        
        let partnerCategory = UNNotificationCategory(
            identifier: "PARTNER_VOTE",
            actions: [checkNowAction],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([
            mealCategory,
            planningCategory,
            partnerCategory
        ])
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let actionIdentifier = response.actionIdentifier
        let categoryIdentifier = response.notification.request.content.categoryIdentifier
        
        switch categoryIdentifier {
        case "MEAL_REMINDER":
            handleMealReminderAction(actionIdentifier, userInfo: response.notification.request.content.userInfo)
        case "WEEKLY_PLANNING":
            handleWeeklyPlanningAction(actionIdentifier)
        case "PARTNER_VOTE":
            handlePartnerVoteAction(actionIdentifier)
        default:
            break
        }
        
        completionHandler()
    }
    
    private func handleMealReminderAction(_ action: String, userInfo: [AnyHashable: Any]) {
        switch action {
        case "VIEW_MEAL":
            if let mealIdString = userInfo["mealId"] as? String,
               let mealId = UUID(uuidString: mealIdString) {
                // Navigate to meal detail
                NotificationCenter.default.post(
                    name: .showMealDetail,
                    object: nil,
                    userInfo: ["mealId": mealId]
                )
            }
        case "SNOOZE_MEAL":
            // Reschedule for 30 minutes later
            if let mealIdString = userInfo["mealId"] as? String {
                let content = UNMutableNotificationContent()
                content.title = "Time to cook!"
                content.body = "Don't forget about tonight's meal"
                content.sound = .default
                
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1800, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "meal-snooze-\(mealIdString)",
                    content: content,
                    trigger: trigger
                )
                
                UNUserNotificationCenter.current().add(request)
            }
        default:
            break
        }
    }
    
    private func handleWeeklyPlanningAction(_ action: String) {
        switch action {
        case "PLAN_NOW":
            // Navigate to meal planning
            NotificationCenter.default.post(name: .showMealPlanning, object: nil)
        case "REMIND_LATER":
            // Schedule for 8 PM today
            let content = UNMutableNotificationContent()
            content.title = "Plan your meals!"
            content.body = "Don't forget to plan this week's meals"
            content.sound = .default
            
            var dateComponents = DateComponents()
            dateComponents.hour = 20
            dateComponents.minute = 0
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            let request = UNNotificationRequest(
                identifier: "planning-reminder-later",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request)
        default:
            break
        }
    }
    
    private func handlePartnerVoteAction(_ action: String) {
        if action == "CHECK_VOTES" {
            // Navigate to partner view
            NotificationCenter.default.post(name: .showPartnerVotes, object: nil)
        }
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let showMealDetail = Notification.Name("showMealDetail")
    static let showMealPlanning = Notification.Name("showMealPlanning")
    static let showPartnerVotes = Notification.Name("showPartnerVotes")
}