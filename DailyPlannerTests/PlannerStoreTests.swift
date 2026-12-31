import Foundation
import Testing

@testable import DailyPlanner

@MainActor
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

        let now = Calendar.current.date(
            from: DateComponents(
                year: 2026,
                month: 1,
                day: 1,
                hour: 10
            )
        )!
        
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
    @Test
    func updatesExistingActivity() {

        let original = makeActivity()

        let store = PlannerStore(
            activities: [original]
        )

        var updated = original

        updated.title = "Study SwiftUI"

        updated.endTime = original.endTime
            .addingTimeInterval(1800)

        let result = store.updateActivity(updated)

        #expect(result)
        #expect(store.activities.count == 1)

        #expect(
            store.activities.first?.id == original.id
        )

        #expect(
            store.activities.first?.title == "Study SwiftUI"
        )

        #expect(
            store.activities.first?.durationMinutes == 90
        )
    }
    
    @Test
    func rejectsUnknownActivityID() {

        let original = makeActivity()

        let store = PlannerStore(
            activities: [original]
        )

        let unknownActivity = makeActivity(
            title: "Unknown activity"
        )

        let result = store.updateActivity(
            unknownActivity
        )

        #expect(!result)
        #expect(store.activities.count == 1)

        #expect(
            store.activities.first?.id == original.id
        )
    }
    
    @Test
    func rejectsInvalidActivityUpdate() {

        let original = makeActivity()

        let store = PlannerStore(
            activities: [original]
        )

        var updated = original

        updated.title = "   "

        let result = store.updateActivity(updated)

        #expect(!result)

        #expect(
            store.activities.first?.title == original.title
        )
    }
    
    @Test
    func removesOnlySelectedActivity() {

        let first = makeActivity(
            title: "Learn Swift"
        )

        let second = makeActivity(
            title: "Learn Swift"
        )

        let store = PlannerStore(
            activities: [first, second]
        )

        let result = store.removeActivity(
            id: first.id
        )

        #expect(result)

        #expect(store.activities.count == 1)

        #expect(
            store.activities.first?.id == second.id
        )
    }
    
    @Test
    func rejectsRemovingUnknownActivity() {

        let activity = makeActivity()

        let store = PlannerStore(
            activities: [activity]
        )

        let result = store.removeActivity(
            id: UUID()
        )

        #expect(!result)

        #expect(store.activities.count == 1)

        #expect(
            store.activities.first?.id == activity.id
        )
    }
    
    @Test
    func updatesNextActivityAfterDeleting() {

        let now = Calendar.current.date(
            from: DateComponents(
                year: 2026,
                month: 1,
                day: 1,
                hour: 10
            )
        )!

        let first = makeActivity(
            title: "Learn Swift",
            start: now.addingTimeInterval(1800)
        )

        let second = makeActivity(
            title: "Exercise",
            start: now.addingTimeInterval(7200)
        )

        let store = PlannerStore(
            activities: [first, second]
        )

        #expect(
            store.nextActivity(at: now)?.id == first.id
        )

        let result = store.removeActivity(
            id: first.id
        )

        #expect(result)

        #expect(
            store.nextActivity(at: now)?.id == second.id
        )
    }
    
    @Test
    func rejectsOverlappingActivity() {

        let existing = makeActivity()

        let store = PlannerStore(
            activities: [existing]
        )

        let overlapping = makeActivity(
            title: "New activity",
            start: existing.startTime
                .addingTimeInterval(1800)
        )

        let result = store.addActivity(overlapping)

        #expect(!result)
        #expect(store.activities.count == 1)
        #expect(store.activities.first?.id == existing.id)
    }
    
    @Test
    func allowsAdjacentActivity() {

        let existing = makeActivity()

        let store = PlannerStore(
            activities: [existing]
        )

        let adjacent = makeActivity(
            title: "Next activity",
            start: existing.endTime
        )

        let result = store.addActivity(adjacent)

        #expect(result)
        #expect(store.activities.count == 2)
    }
    
    @Test
    func excludesOriginalActivityWhenUpdating() {

        let original = makeActivity()

        let store = PlannerStore(
            activities: [original]
        )

        var updated = original

        updated.title = "Updated activity"

        let result = store.updateActivity(updated)

        #expect(result)
        #expect(store.activities.count == 1)

        #expect(
            store.activities.first?.title
                == "Updated activity"
        )
    }
    
    @Test
    func rejectsOverlappingUpdate() {

        let first = makeActivity(
            title: "Team meeting"
        )

        let second = makeActivity(
            title: "Learn Swift",
            start: first.endTime
        )

        let store = PlannerStore(
            activities: [first, second]
        )

        var updated = second

        updated.startTime = first.startTime
            .addingTimeInterval(1800)

        let result = store.updateActivity(updated)

        #expect(!result)
        #expect(store.activities.count == 2)

        let unchanged = store.activities.first {
            $0.id == second.id
        }

        #expect(
            unchanged?.startTime == second.startTime
        )

        #expect(
            unchanged?.endTime == second.endTime
        )
    }
}
