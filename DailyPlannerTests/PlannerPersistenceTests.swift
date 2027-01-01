import Foundation
import SwiftData
import Testing

@testable import DailyPlanner

@MainActor
struct PlannerPersistenceTests {

    private func makeActivity(
        title: String = "Learn Swift"
    ) -> Activity {

        let start = Date(
            timeIntervalSince1970: 3600
        )

        return Activity(
            title: title,
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal
        )
    }
    
    @Test
    func loadsPersistedActivitiesOnInitialization() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let persistence = ActivityPersistence(
            container: container
        )

        let activity = makeActivity()

        try persistence.create(activity)

        let store = try PlannerStore(
            persistence: ActivityPersistence(
                container: container
            )
        )

        #expect(store.activities.count == 1)
        #expect(store.activities.first?.id == activity.id)
    }
    
    @Test
    func synchronizesCRUDWithDatabase() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let persistence = ActivityPersistence(
            container: container
        )

        let store = try PlannerStore(
            persistence: persistence
        )

        let original = makeActivity()

        // Create

        #expect(store.addActivity(original))
        #expect(store.activities.count == 1)

        let created = try ActivityPersistence(
            container: container
        ).fetch(id: original.id)

        #expect(created?.title == original.title)

        // Update

        var updated = original

        updated.title = "Study SwiftUI"

        #expect(store.updateActivity(updated))

        let restored = try ActivityPersistence(
            container: container
        ).fetch(id: original.id)

        #expect(store.activities.first?.title == updated.title)
        #expect(restored?.title == updated.title)

        // Delete

        #expect(store.removeActivity(id: original.id))

        let remaining = try ActivityPersistence(
            container: container
        ).fetchAll()

        #expect(store.activities.isEmpty)
        #expect(remaining.isEmpty)
    }
    
    @Test
    func rejectsOverlapWithoutWritingToDatabase() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let persistence = ActivityPersistence(
            container: container
        )

        let store = try PlannerStore(
            persistence: persistence
        )

        let first = makeActivity(title: "First")
        let second = makeActivity(title: "Second")

        #expect(store.addActivity(first))
        #expect(!store.addActivity(second))

        let saved = try persistence.fetchAll()

        #expect(saved.count == 1)
        #expect(saved.first?.id == first.id)
        #expect(store.activities.count == 1)
    }
    
    private enum SimulatedPersistenceError: Error {

        case unavailable
    }

    @MainActor
    private final class FailingActivityPersistence:
        ActivityPersisting {
        
        var shouldFailFetch = false

        private let initialActivities: [Activity]

        init(activities: [Activity] = []) {

            self.initialActivities = activities
        }

        func fetchAll() throws -> [Activity] {

            initialActivities
        }
        
       
        func fetch(
            in interval: DateInterval
        ) throws -> [Activity] {

            if shouldFailFetch {

                throw SimulatedPersistenceError.unavailable
            }
            
            return initialActivities.filter { activity in

                ActivityValidation.overlaps(
                    start: activity.startTime,
                    end: activity.endTime,
                    otherStart: interval.start,
                    otherEnd: interval.end
                )
            }
        }

        func create(_ activity: Activity) throws {

            throw SimulatedPersistenceError.unavailable
        }

        func update(_ activity: Activity) throws {

            throw SimulatedPersistenceError.unavailable
        }

        func delete(id: UUID) throws {

            throw SimulatedPersistenceError.unavailable
        }
    }
    
    @Test
    func failedCreateDoesNotChangeState() throws {

        let store = try PlannerStore(
            persistence: FailingActivityPersistence()
        )

        let activity = makeActivity()

        #expect(!store.addActivity(activity))
        #expect(store.activities.isEmpty)
        #expect(store.lastError != nil)
    }
    
    @Test
    func failedUpdatePreservesOriginalActivity() throws {

        let original = makeActivity()

        let store = try PlannerStore(
            persistence: FailingActivityPersistence(
                activities: [original]
            )
        )

        var updated = original

        updated.title = "Updated title"

        #expect(!store.updateActivity(updated))

        #expect(store.activities.count == 1)
        #expect(store.activities.first?.title == original.title)
        #expect(store.lastError != nil)
    }
    
    @Test
    func failedDeletePreservesActivity() throws {

        let original = makeActivity()

        let store = try PlannerStore(
            persistence: FailingActivityPersistence(
                activities: [original]
            )
        )

        #expect(!store.removeActivity(id: original.id))

        #expect(store.activities.count == 1)
        #expect(store.activities.first?.id == original.id)
        #expect(store.lastError != nil)
    }
    
    @Test
    func loadsOnlySelectedDay() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let persistence = ActivityPersistence(
            container: container
        )

        let day = try #require(
            CalendarDay(containing: Date())
        )
        
        var today = makeActivity(title: "Today")

        today.startTime = day.start.addingTimeInterval(36000)
        today.endTime = today.startTime.addingTimeInterval(3600)

        var tomorrow = makeActivity(title: "Tomorrow")

        tomorrow.startTime = day.end.addingTimeInterval(36000)
        tomorrow.endTime = tomorrow.startTime.addingTimeInterval(3600)

        try persistence.create(today)
        try persistence.create(tomorrow)

        let store = try PlannerStore(
            persistence: persistence,
            date: day.start
        )

        #expect(store.activities.count == 1)

        #expect(store.activities.first?.id == today.id)

        #expect(store.loadedDay == day)

        #expect(store.loadActivities(for: day.end))

        #expect(store.activities.count == 1)

        #expect(store.activities.first?.id == tomorrow.id)
    }
    
    @Test
    func rejectsActivityOutsideLoadedDay() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let persistence = ActivityPersistence(
            container: container
        )

        let day = try #require(
            CalendarDay(containing: Date())
        )

        let store = try PlannerStore(
            persistence: persistence,
            date: day.start
        )

        var activity = makeActivity()

        activity.startTime = day.end
        activity.endTime = day.end.addingTimeInterval(3600)

        #expect(!store.addActivity(activity))

        #expect(store.activities.isEmpty)

        let saved = try persistence.fetchAll()

        #expect(saved.isEmpty)
    }
    
    @MainActor
    private final class CountingPersistence:
        ActivityPersisting {

        var fetchCount = 0

        func fetchAll() throws -> [Activity] {
            []
        }

        func fetch(
            in interval: DateInterval
        ) throws -> [Activity] {

            fetchCount += 1

            return []
        }

        func create(_ activity: Activity) throws {}

        func update(_ activity: Activity) throws {}

        func delete(id: UUID) throws {}
    }
    
    @Test
    func avoidsFetchingAgainOnSameDay() throws {

        let persistence = CountingPersistence()

        let day = try #require(
            CalendarDay(containing: Date())
        )

        let store = try PlannerStore(
            persistence: persistence,
            date: day.start
        )

        #expect(persistence.fetchCount == 1)

        store.ensureActivitiesLoaded(
            for: day.start.addingTimeInterval(3600)
        )

        store.ensureActivitiesLoaded(
            for: day.start.addingTimeInterval(7200)
        )

        #expect(persistence.fetchCount == 1)

        store.ensureActivitiesLoaded(
            for: day.end
        )

        #expect(persistence.fetchCount == 2)
    }
    
    @Test
    func rejectsUpdateOutsideLoadedDay() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let persistence = ActivityPersistence(
            container: container
        )

        let day = try #require(
            CalendarDay(containing: Date())
        )

        let store = try PlannerStore(
            persistence: persistence,
            date: day.start
        )

        var original = makeActivity()

        original.startTime =
            day.start.addingTimeInterval(36000)

        original.endTime =
            original.startTime.addingTimeInterval(3600)

        #expect(store.addActivity(original))

        var updated = original

        updated.startTime =
            day.end.addingTimeInterval(36000)

        updated.endTime =
            updated.startTime.addingTimeInterval(3600)

        #expect(!store.updateActivity(updated))

        #expect(store.lastError == .outsideLoadedDay)

        #expect(
            store.activities.first?.startTime
                == original.startTime
        )

        let saved = try persistence.fetch(
            id: original.id
        )

        #expect(
            saved?.startTime == original.startTime
        )
    }
    
    @Test
    func preservesStateWhenFetchFailsAndRecovers() throws {

        let day = try #require(
            CalendarDay(containing: Date())
        )

        var today = makeActivity(title: "Today")

        today.startTime =
            day.start.addingTimeInterval(36000)

        today.endTime =
            today.startTime.addingTimeInterval(3600)

        let persistence = FailingActivityPersistence(
            activities: [today]
        )

        let store = try PlannerStore(
            persistence: persistence,
            date: day.start
        )

        persistence.shouldFailFetch = true

        #expect(
            !store.loadActivities(for: day.end)
        )

        #expect(store.loadedDay == day)

        #expect(
            store.activities.first?.id == today.id
        )

        #expect(store.loadingError != nil)

        #expect(
            !store.removeActivity(id: today.id)
        )

        #expect(
            store.lastError == .activitiesUnavailable
        )

        persistence.shouldFailFetch = false

        #expect(
            store.loadActivities(for: day.end)
        )

        #expect(store.loadingError == nil)

        #expect(store.activities.isEmpty)

        #expect(
            store.loadedDay ==
                CalendarDay(containing: day.end)
        )
    }
    
    
}
