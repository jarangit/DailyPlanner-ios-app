import Foundation
import Testing

@testable import DailyPlanner

struct ActivityValidationTests {

    @Test(arguments: [
        "",
        " ",
        "   ",
        "\n",
        "\t"
    ])
    func rejectsEmptyTitles(title: String) {

        #expect(
            !ActivityValidation.isTitleValid(title)
        )
    }

    @Test
    func normalizesTitle() {

        let result = ActivityValidation.normalizedTitle(
            "  Team meeting  "
        )

        #expect(result == "Team meeting")

        #expect(
            ActivityValidation.isTitleValid(result)
        )
    }

    @Test(arguments: [-60, 0, 59, 60, 3600])
    func validatesTimeRange(seconds: Int) {

        let start = Date(
            timeIntervalSince1970: 3600
        )

        let end = start.addingTimeInterval(
            TimeInterval(seconds)
        )

        #expect(
            ActivityValidation.isTimeRangeValid(
                start: start,
                end: end
            ) == (seconds >= 60)
        )
    }

    @Test
    func validatesPlanningWindowBoundaries() {

        let dayStart = Date(
            timeIntervalSince1970: 0
        )

        let dayEnd = dayStart
            .addingTimeInterval(15 * 3600)

        #expect(
            ActivityValidation.isWithinPlanningWindow(
                start: dayStart,
                end: dayEnd,
                dayStart: dayStart,
                dayEnd: dayEnd
            )
        )

        #expect(
            !ActivityValidation.isWithinPlanningWindow(
                start: dayStart.addingTimeInterval(-60),
                end: dayEnd,
                dayStart: dayStart,
                dayEnd: dayEnd
            )
        )

        #expect(
            !ActivityValidation.isWithinPlanningWindow(
                start: dayStart,
                end: dayEnd.addingTimeInterval(60),
                dayStart: dayStart,
                dayEnd: dayEnd
            )
        )
    }
    
    @Test(arguments: [
        [0, 60, 60, 120, 0],
        [0, 60, 90, 120, 0],
        [0, 60, 30, 90, 1],
        [0, 60, 15, 45, 1],
        [15, 45, 0, 60, 1],
        [0, 60, 0, 60, 1],
        [60, 120, 0, 60, 0],
        [0, 0, 0, 60, 0],
        [60, 0, 0, 120, 0]
    ])
    func detectsTimeOverlap(values: [Int]) {

        let base = Date(timeIntervalSince1970: 0)

        func time(_ minutes: Int) -> Date {

            base.addingTimeInterval(
                TimeInterval(minutes * 60)
            )
        }

        let result = ActivityValidation.overlaps(
            start: time(values[0]),
            end: time(values[1]),
            otherStart: time(values[2]),
            otherEnd: time(values[3])
        )

        let expected = values[4] == 1

        #expect(result == expected)
    }
}
