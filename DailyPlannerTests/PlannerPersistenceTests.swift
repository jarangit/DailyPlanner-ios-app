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

        private let initialActivities: [Activity]

        init(activities: [Activity] = []) {

            self.initialActivities = activities
        }

        func fetchAll() throws -> [Activity] {

            initialActivities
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
}
