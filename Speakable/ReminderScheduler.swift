//
//  ReminderScheduler.swift
//  Speakable
//
//  Created by Felix Cornejo on 12/7/26.
//

import Foundation
import EventKit
import UserNotifications

class ReminderScheduler {
    private let eventStore = EKEventStore()

    // Shows the "Allow notifications?" and "Allow calendar?" popups
    func requestAccess() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        _ = try? await eventStore.requestWriteOnlyAccessToEvents()
    }

    func schedule(_ reminder: ReminderItem) async {
        // Skip reminders with no time, or times in the past
        guard let date = ReminderScheduler.parseDate(reminder.date), date > Date() else { return }

        // 1. Phone notification at that exact time
        let content = UNMutableNotificationContent()
        content.title = "Reminder"
        content.body = reminder.title
        content.sound = .default

        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)

        // 2. Calendar event (syncs to Google Calendar, see setup)
        let event = EKEvent(eventStore: eventStore)
        event.title = reminder.title
        event.startDate = date
        event.endDate = date.addingTimeInterval(30 * 60)          // 30 min long
        event.calendar = eventStore.defaultCalendarForNewEvents
        event.addAlarm(EKAlarm(relativeOffset: -15 * 60))         // alert 15 min before
        try? eventStore.save(event, span: .thisEvent)
    }

    // Turns "2026-12-08T09:00:00" into a Date, and back
    static func parseDate(_ text: String) -> Date? {
        makeFormatter().date(from: text)
    }

    static func format(_ date: Date) -> String {
        makeFormatter().string(from: date)
    }

    static func makeFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formatter
    }
}
