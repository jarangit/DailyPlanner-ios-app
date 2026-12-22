import Foundation
import Testing

@testable import DailyPlanner

struct ActivityTimeDefaultsTests {

    @Test(arguments: [
        [7, 30, 8, 0],
        [10, 23, 10, 30],
        [10, 45, 10, 45],
        [10, 59, 11, 0],
        [22, 30, 22, 0],
        [23, 30, 22, 0]
    ])
    func resolvesDefaultTime(values: [Int]) {

        var calendar = Calendar(
            identifier: .gregorian
        )

        calendar.timeZone = TimeZone(
            secondsFromGMT: 0
        )!

        let date = calendar.date(
            from: DateComponents(
                year: 2026,
                month: 12,
                day: 22,
                hour: values[0],
                minute: values[1],
                second: 0
            )
        )!

        let interval = ActivityTimeDefaults.make(
            for: date,
            calendar: calendar
        )

        #expect(
            calendar.component(
                .hour,
                from: interval.start
            ) == values[2]
        )

        #expect(
            calendar.component(
                .minute,
                from: interval.start
            ) == values[3]
        )

        #expect(interval.duration == 3600)
    }
}
