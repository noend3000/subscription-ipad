// Shared by: SUBSCRIPTION (app) + SubscriptionReport (extension)

import Foundation
import DeviceActivity

/// The reporting windows. Each window has its own report "context", so the
/// extension knows which period the app asked for without any extra messaging.
enum ReportPeriod: String, CaseIterable, Identifiable, Codable {
    case day, week, month
    var id: String { rawValue }

    var title: String {
        switch self {
        case .day: "Today"
        case .week: "7 days"
        case .month: "30 days"
        }
    }
    var days: Int {
        switch self {
        case .day: 1
        case .week: 7
        case .month: 30
        }
    }
    var previousLabel: String {
        switch self {
        case .day: "yesterday"
        case .week: "the 7 days before"
        case .month: "the 30 days before"
        }
    }

    var usageContext: DeviceActivityReport.Context {
        switch self {
        case .day: .usageDay
        case .week: .usageWeek
        case .month: .usageMonth
        }
    }

    /// Start of the current window and of the previous (comparison) window.
    func bounds(now: Date = .now, calendar: Calendar = .current) -> (currentStart: Date, previousStart: Date) {
        let today = calendar.startOfDay(for: now)
        let current = calendar.date(byAdding: .day, value: -(days - 1), to: today) ?? today
        let previous = calendar.date(byAdding: .day, value: -days, to: current) ?? current
        return (current, previous)
    }
}

extension DeviceActivityReport.Context {
    static let usageDay   = Self("subscription.usage.day")
    static let usageWeek  = Self("subscription.usage.week")
    static let usageMonth = Self("subscription.usage.month")
    static let summary    = Self("subscription.summary.week")
    static let value      = Self("subscription.value.month")
}
