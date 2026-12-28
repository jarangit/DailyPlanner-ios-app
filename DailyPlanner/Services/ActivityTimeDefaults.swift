import Foundation

enum ActivityTimeDefaults {
    static func make(
        for date: Date,
        calendar: Calendar = .current
    ) -> DateInterval {

        let window = PlanningWindow(
            for: date,
            calendar: calendar
        )
        
        
        let dayStart = window.start
        let dayEnd = window.end

        let minuteStart = calendar.dateInterval(
            of: .minute,
            for: date
        )?.start ?? date

        let minute = calendar.component(
            .minute,
            from: minuteStart
        )

        let remainder = minute % 15

        var minutesToAdd = (15 - remainder) % 15

        if minutesToAdd == 0 && date > minuteStart {
            minutesToAdd = 15
        }

        let roundedStart = calendar.date(
            byAdding: .minute,
            value: minutesToAdd,
            to: minuteStart
        ) ?? minuteStart

        let latestStart = dayEnd
            .addingTimeInterval(-3600)

        let start = min(
            max(roundedStart, dayStart),
            latestStart
        )

        let end = start.addingTimeInterval(3600)

        return DateInterval(
            start: start,
            end: end
        )
    }
}
