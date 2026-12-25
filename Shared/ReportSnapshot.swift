// Shared by: SUBSCRIPTION (app) + SubscriptionReport (extension)

import Foundation

/// What the app shares with the report extension: which app token belongs to
/// which subscription, and what that subscription costs per month.
/// It contains NO usage data. Usage data never leaves the extension.
struct ReportSnapshot: Codable {
    struct Item: Codable, Identifiable {
        var id: UUID
        var name: String
        /// Monthly cost converted to the user's preferred currency, or nil when
        /// no exchange rate is set for the subscription's currency.
        var monthlyCost: Double?
        /// JSON-encoded `ApplicationToken` from FamilyActivityPicker (opaque).
        var appTokenData: Data?
        var isActive: Bool
    }

    var currencyCode: String
    var goodValuePerHour: Double
    var lowValuePerHour: Double
    var items: [Item]
    var generatedAt: Date

    static func load() -> ReportSnapshot? {
        guard let url = AppGroup.snapshotURL,
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(ReportSnapshot.self, from: data)
    }
}

/// Formatting helpers used on both sides.
enum Fmt {
    static func money(_ value: Double?, _ code: String) -> String {
        guard let value else { return "—" }
        return value.formatted(.currency(code: code).precision(.fractionLength(code == "KRW" || code == "JPY" || code == "IDR" ? 0 : 2)))
    }

    static func duration(_ seconds: TimeInterval) -> String {
        if seconds < 60 { return seconds <= 0 ? "0 min" : "<1 min" }
        let f = DateComponentsFormatter()
        f.allowedUnits = seconds >= 3600 ? [.hour, .minute] : [.minute]
        f.unitsStyle = .abbreviated
        return f.string(from: seconds) ?? "—"
    }

    static func hours(_ h: Double) -> String {
        h.formatted(.number.precision(.fractionLength(h < 10 ? 1 : 0))) + " h"
    }
}
