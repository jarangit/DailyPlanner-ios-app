import Foundation
import Testing

@testable import DailyPlanner

struct CalendarDayTests {

    @Test
    func resolvesCalendarDayBoundaries() throws {

        var calendar = Calendar(
            identifier: .gregorian
        )

        calendar.timeZone = try #require(
            TimeZone(identifier: "Asia/Bangkok")
        )

        let date = try #require(
            calendar.date(
                from: DateComponents(
                    year: 2026,
                    month: 12,
                    day: 31,
                    hour: 14
                )
            )
        )

        let day = CalendarDay(
            containing: date,
            calendar: calendar
        )

        #expect(
            calendar.component(.hour, from: day.start) == 0
        )

        #expect(
            calendar.component(.day, from: day.start) == 31
        )

        #expect(
            calendar.component(.day, from: day.end) == 1
        )

        #expect(day.contains(date))

        #expect(day.contains(day.start))

        #expect(!day.contains(day.end))
    }

    @Test(arguments: [
        [3, 8, 23],
        [11, 1, 25]
    ])
    func supportsDaylightSavingTime(
        values: [Int]
    ) throws {

        var calendar = Calendar(
            identifier: .gregorian
        )

        calendar.timeZone = try #require(
            TimeZone(identifier: "America/New_York")
        )

        let date = try #require(
            calendar.date(
                from: DateComponents(
                    year: 2026,
                    month: values[0],
                    day: values[1],
                    hour: 12
                )
            )
        )

        let day = CalendarDay(
            containing: date,
            calender: calendar
        )

        #expect(
            day.interval.duration
                == Double(values[2]) * 3600
        )
    }
}
