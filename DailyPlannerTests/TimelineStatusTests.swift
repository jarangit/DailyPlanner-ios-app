import Foundation
import Testing

@testable import DailyPlanner

struct TimelineBuilderTests {

    @Test
    func calculatesFreeTimeBetweenActivities() {

        let dayStart = Date(
            timeIntervalSince1970: 0
        )

        let dayEnd = dayStart
            .addingTimeInterval(4 * 3600)

        let activity = Activity(
            title: "Meeting",
            startTime: dayStart
                .addingTimeInterval(3600),
            endTime: dayStart
                .addingTimeInterval(2 * 3600),
            category: .work
        )

        let items = TimelineBuilder.build(
            activities: [activity],
            from: dayStart,
            to: dayEnd
        )

        let freeTimes = items.compactMap(
            \.freeTimeInterval
        )

        #expect(items.count == 3)

        #expect(freeTimes == [
            DateInterval(
                start: dayStart,
                end: activity.startTime
            ),
            DateInterval(
                start: activity.endTime,
                end: dayEnd
            )
        ])
    }
    
    @Test
    func overlappingActivitiesDoNotCreateFalseFreeTime() {

        let start = Date(timeIntervalSince1970: 0)
        let end = start.addingTimeInterval(4 * 3600)

        let activities = [
            Activity(
                title: "Activity A",
                startTime: start,
                endTime: start.addingTimeInterval(2 * 3600),
                category: .work
            ),
            Activity(
                title: "Activity B",
                startTime: start.addingTimeInterval(3600),
                endTime: start.addingTimeInterval(3 * 3600),
                category: .work
            )
        ]

        let items = TimelineBuilder.build(
            activities: activities,
            from: start,
            to: end
        )

        let freeTimes = items.compactMap(
            \.freeTimeInterval
        )

        #expect(freeTimes == [
            DateInterval(
                start: start.addingTimeInterval(3 * 3600),
                end: end
            )
        ])
    }
}
