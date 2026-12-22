import Foundation

enum ActivityTimeDefaults {

    static func make(
        for date: Date,
        calendar: Calendar = .current
    ) -> DateInterval {

        let dayStart = calendar.date(
            bySettingHour: 8,
            minute: 0,
            second: 0,
            of: date
        ) ?? date

        let dayEnd = calendar.date(
            bySettingHour: 23,
            minute: 0,
            second: 0,
            of: date
        ) ?? date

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
