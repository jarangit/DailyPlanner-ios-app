import Foundation
import SwiftData
import Testing

@testable import DailyPlanner

@MainActor
struct PersistenceRollbackTests {

    private enum SimulatedSaveError: Error {
        case unavailable
    }

    @Test
    func failedSaveRollsBackPendingUpdate() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        var shouldFailSave = false

        let persistence = ActivityPersistence(
            container: container,
            saveContext: { context in

                if shouldFailSave {
                    throw SimulatedSaveError.unavailable
                }

                try context.save()
            }
        )

        let store = try PlannerStore(
            persistence: persistence
        )

        let start = Date(
            timeIntervalSince1970: 36000
        )

        let original = Activity(
            title: "Learn Swift",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal
        )

        // 1. Save original activity

        try #require(
            store.addActivity(original)
        )

        // 2. Simulate save failure

        shouldFailSave = true

        var updated = original

        updated.title = "Learn SwiftUI"

        #expect(
            !store.updateActivity(updated)
        )

        // 3. Verify store state

        #expect(
            store.lastError == .persistenceFailure
        )

        #expect(
            store.activities.first?.title == original.title
        )

        // 4. Verify rollback in the same context

        let restored = try #require(
            try persistence.fetch(id: original.id)
        )

        #expect(restored.title == original.title)

        // 5. Recover and save another activity

        shouldFailSave = false

        let another = Activity(
            title: "Read a book",
            startTime: start.addingTimeInterval(7200),
            endTime: start.addingTimeInterval(10800),
            category: .personal
        )

        try #require(
            store.addActivity(another)
        )

        // 6. Verify failed update was not saved later

        let reader = ActivityPersistence(
            container: container
        )

        let saved = try #require(
            try reader.fetch(id: original.id)
        )

        #expect(saved.title == original.title)

        let anotherSaved = try reader.fetch(
            id: another.id
        )

        #expect(anotherSaved != nil)

        #expect(store.lastError == nil)
    }
}
