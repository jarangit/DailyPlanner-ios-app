import Foundation
import Testing

@testable import DailyPlanner

struct PlannerStoreTests {

    private func makeActivity(
        title: String = "Learn Swift",
        start: Date = Date(
            timeIntervalSince1970: 3600
        ),
        duration: TimeInterval = 3600
    ) -> Activity {

        Activity(
            title: title,
            startTime: start,
            endTime: start.addingTimeInterval(duration),
            category: .personal
        )
    }

    @Test
    func addsValidActivity() {

        let store = PlannerStore()

        let activity = makeActivity()

        let result = store.addActivity(activity)

        #expect(result)
        #expect(store.activities.count == 1)
        #expect(store.activities.first?.id == activity.id)
    }

    @Test
    func rejectsInvalidActivity() {

        let store = PlannerStore()

        let activity = makeActivity(
            title: "   "
        )

        let result = store.addActivity(activity)

        #expect(!result)
        #expect(store.activities.isEmpty)
    }

    @Test
    func rejectsDuplicateActivityID() {

        let store = PlannerStore()

        let activity = makeActivity()

        let firstResult = store.addActivity(activity)

        let secondResult = store.addActivity(activity)

        #expect(firstResult)
        #expect(!secondResult)
        #expect(store.activities.count == 1)
    }

    @Test
    func updatesNextActivityAfterAdding() {

        let now = Date(
            timeIntervalSince1970: 3600
        )

        let laterActivity = makeActivity(
            title: "Exercise",
            start: now.addingTimeInterval(7200)
        )

        let store = PlannerStore(
            activities: [laterActivity]
        )

        let newActivity = makeActivity(
            title: "Learn Swift",
            start: now.addingTimeInterval(1800)
        )

        #expect(
            store.nextActivity(at: now)?.id
                == laterActivity.id
        )

        store.addActivity(newActivity)

        #expect(
            store.nextActivity(at: now)?.id
                == newActivity.id
        )
    }
}
