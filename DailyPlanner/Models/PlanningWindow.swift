import Foundation

struct PlanningWindow {

    static let startHour = 8
    static let endHour = 23

    let start: Date
    let end: Date

    init(
        for date: Date,
        calendar: Calendar = .current
    ) {

        start = calendar.date(
            bySettingHour: Self.startHour,
            minute: 0,
            second: 0,
            of: date
        ) ?? date

        end = calendar.date(
            bySettingHour: Self.endHour,
            minute: 0,
            second: 0,
            of: date
        ) ?? date
    }

    var durationMinutes: Int {
        Int(end.timeIntervalSince(start) / 60)
    }
}
