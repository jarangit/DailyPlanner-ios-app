
import Foundation

enum ActivitySampleData {

    static func makeActivities(
        for date: Date = Date()
    ) -> [Activity] {

        let calendar = Calendar.current

        let startOfDay = calendar.startOfDay(
            for: date
        )

        func time(_ hour: Int, _ minute: Int = 0) -> Date {
            calendar.date(
                bySettingHour: hour,
                minute: minute,
                second: 0,
                of: startOfDay
            ) ?? startOfDay
        }

        return [
            Activity(
                title: "Walk around",
                startTime: time(8),
                endTime: time(9),
                category: .personal,
            ),
            Activity(
                title: "Team meeting",
                startTime: time(10),
                endTime: time(11),
                category: .work,
                note: "Discuss the project progress"
            ),
            Activity(
                title: "Lunch break",
                startTime: time(12),
                endTime: time(13),
                category: .personal
            ),
            Activity(
                title: "Read a book",
                startTime: time(14),
                endTime: time(15, 30),
                category: .personal
            ),
            Activity(
                title: "Exercise",
                startTime: time(18),
                endTime: time(19),
                category: .personal
            ),
            Activity(
                title: "Learn coding",
                startTime: time(21),
                endTime: time(22),
                category: .personal
            ),
            Activity(
                title: "Play game",
                startTime: time(22),
                endTime: time(23),
                category: .personal
            )
        ]
    }
}
