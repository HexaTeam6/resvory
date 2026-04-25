import Foundation
import UserNotifications
import ComposableArchitecture

struct NotificationClient {
    var requestAuthorization: @Sendable () async throws -> Bool
    var scheduleExpiryNotification: @Sendable (FridgeItem) async throws -> Void
    var removeNotification: @Sendable (String) async throws -> Void
}

extension NotificationClient: DependencyKey {
    static let liveValue = NotificationClient(
        requestAuthorization: {
            let center = UNUserNotificationCenter.current()
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        },
        scheduleExpiryNotification: { fridgeItem in
            guard let ingredientName = fridgeItem.ingredient?.name else { return }

            let content = UNMutableNotificationContent()
            content.title = "Ingredient Expiring Soon"
            content.body = "\(ingredientName) will expire on \(fridgeItem.expiryDate.formatted(date: .abbreviated, time: .omitted))"
            content.sound = .default

            let triggerDate = Calendar.current.date(
                byAdding: .day, value: -2, to: fridgeItem.expiryDate
            ) ?? fridgeItem.expiryDate

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour], from: triggerDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

            let id = "expiry-\(fridgeItem.persistentModelID.hashValue)"
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
            try await UNUserNotificationCenter.current().add(request)
        },
        removeNotification: { identifier in
            UNUserNotificationCenter.current().removePendingNotificationRequests(
                withIdentifiers: [identifier]
            )
        }
    )

    static let testValue = NotificationClient(
        requestAuthorization: unimplemented("\(Self.self).requestAuthorization"),
        scheduleExpiryNotification: unimplemented("\(Self.self).scheduleExpiryNotification"),
        removeNotification: unimplemented("\(Self.self).removeNotification")
    )
}

extension DependencyValues {
    var notificationClient: NotificationClient {
        get { self[NotificationClient.self] }
        set { self[NotificationClient.self] = newValue }
    }
}
