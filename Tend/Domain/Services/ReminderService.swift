//
//  ReminderService.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Schedules weekly local reminders phrased as implementation intentions.
//

import UserNotifications

struct ReminderService {
    struct Plan {
        let id: String
        let title: String
        let body: String
        let weekdays: [Int]
        let hour: Int
        let minute: Int
    }

    private var center: UNUserNotificationCenter { .current() }

    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func schedule(_ plan: Plan) async {
        cancel(id: plan.id)
        for weekday in plan.weekdays {
            let content = UNMutableNotificationContent()
            content.title = plan.title
            content.body = plan.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: DateComponents(hour: plan.hour, minute: plan.minute, weekday: weekday),
                repeats: true
            )
            try? await center.add(UNNotificationRequest(identifier: "\(plan.id)-\(weekday)", content: content, trigger: trigger))
        }
    }

    func cancel(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: (1...7).map { "\(id)-\($0)" })
    }
}
