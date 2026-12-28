import Foundation
import Testing

@testable import DailyPlanner

struct PlanningWindowTests {

    @Test
    func resolvesPlanningWindow() {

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
                day: 28,
                hour: 12
            )
        )!

        let window = PlanningWindow(
            for: date,
            calendar: calendar
        )

        #expect(
            calendar.component(
                .hour,
                from: window.start
            ) == 8
        )

        #expect(
            calendar.component(
                .hour,
                from: window.end
            ) == 23
        )

        #expect(
            calendar.isDate(
                window.start,
                inSameDayAs: date
            )
        )

        #expect(
            calendar.isDate(
                window.end,
                inSameDayAs: date
            )
        )

        #expect(window.durationMinutes == 900)
    }
}
