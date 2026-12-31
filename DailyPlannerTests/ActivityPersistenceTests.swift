import Foundation
import SwiftData
import Testing

@testable import DailyPlanner

@MainActor
struct ActivityPersistenceTests {

    private func makeActivity(
        title: String = "Learn Swift",
        start: Date = Date(timeIntervalSince1970: 3600)
    ) -> Activity {

        Activity(
            title: title,
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal,
            note: "Study SwiftData"
        )
    }

    private func makePersistence() throws -> ActivityPersistence {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        return ActivityPersistence(
            container: container
        )
    }
    
    @Test
    func createsAndFetchesActivity() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let writer = ActivityPersistence(
            container: container
        )

        let original = makeActivity()

        try writer.create(original)

        let reader = ActivityPersistence(
            container: container
        )

        let restored = try #require(
            try reader.fetch(id: original.id)
        )

        #expect(restored.id == original.id)
        #expect(restored.title == original.title)
        #expect(restored.startTime == original.startTime)
        #expect(restored.endTime == original.endTime)
        #expect(restored.category == original.category)
        #expect(restored.note == original.note)
    }
    
    @Test
    func rejectsDuplicateActivityID() throws {

        let persistence = try makePersistence()

        let original = makeActivity()

        try persistence.create(original)

        var duplicate = original

        duplicate.title = "Should not overwrite"

        #expect(
            throws: ActivityPersistenceError
                .duplicateID(original.id)
        ) {
            try persistence.create(duplicate)
        }

        let records = try persistence.fetchAll()

        #expect(records.count == 1)
        #expect(records.first?.title == original.title)
    }
    
    @Test
    func updatesExistingActivity() throws {

        let persistence = try makePersistence()

        let original = makeActivity()

        try persistence.create(original)

        var updated = original

        updated.title = "Study SwiftUI"
        updated.category = .work
        updated.note = nil

        try persistence.update(updated)

        let records = try persistence.fetchAll()

        #expect(records.count == 1)
        #expect(records.first?.id == original.id)
        #expect(records.first?.title == "Study SwiftUI")
        #expect(records.first?.category == .work)
        #expect(records.first?.note == nil)
    }
    
    @Test
    func deletesOnlySelectedActivity() throws {

        let persistence = try makePersistence()

        let first = makeActivity(title: "Exercise")

        let second = makeActivity(title: "Exercise")

        try persistence.create(first)
        try persistence.create(second)

        try persistence.delete(id: first.id)

        let records = try persistence.fetchAll()

        #expect(records.count == 1)
        #expect(records.first?.id == second.id)

        let deleted = try persistence.fetch(id: first.id)

        #expect(deleted == nil)
    }
    
    @Test
    func rejectsOperationsForMissingActivity() throws {

        let persistence = try makePersistence()

        let activity = makeActivity()

        #expect(
            throws: ActivityPersistenceError
                .activityNotFound(activity.id)
        ) {
            try persistence.update(activity)
        }

        #expect(
            throws: ActivityPersistenceError
                .activityNotFound(activity.id)
        ) {
            try persistence.delete(id: activity.id)
        }

        let records = try persistence.fetchAll()

        #expect(records.isEmpty)
    }
    
    @Test
    func fetchesActivitiesSortedByStartTime() throws {

        let persistence = try makePersistence()

        let start = Date(timeIntervalSince1970: 3600)

        let first = makeActivity(
            title: "First",
            start: start
        )

        let second = makeActivity(
            title: "Second",
            start: start.addingTimeInterval(3600)
        )

        try persistence.create(second)
        try persistence.create(first)

        let records = try persistence.fetchAll()

        #expect(
            records.map(\.id) == [
                first.id,
                second.id
            ]
        )
    }
    
    @Test
    func invalidUpdatePreservesSavedData() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let writer = ActivityPersistence(
            container: container
        )

        let original = makeActivity()

        try writer.create(original)

        var invalid = original

        invalid.title = "Invalid update"
        invalid.endTime = invalid.startTime

        #expect(
            throws: ActivityMappingError
                .invalidActivity(original.id)
        ) {
            try writer.update(invalid)
        }

        let reader = ActivityPersistence(
            container: container
        )

        let restored = try #require(
            try reader.fetch(id: original.id)
        )

        #expect(restored.title == original.title)
        #expect(restored.endTime == original.endTime)
    }
    
    @Test
    func fetchesOnlyOverlappingActivities() throws {

        let persistence = try makePersistence()

        let start = Date(
            timeIntervalSince1970: 86400
        )

        let end = start.addingTimeInterval(86400)

        let interval = DateInterval(
            start: start,
            end: end
        )

        let previous = makeActivity(
            title: "Previous day",
            start: start.addingTimeInterval(-3600)
        )

        let crossingStart = makeActivity(
            title: "Crossing start",
            start: start.addingTimeInterval(-1800)
        )

        let inside = makeActivity(
            title: "Today",
            start: start.addingTimeInterval(3600)
        )

        let crossingEnd = makeActivity(
            title: "Crossing end",
            start: end.addingTimeInterval(-1800)
        )

        let tomorrow = makeActivity(
            title: "Tomorrow",
            start: end
        )

        try persistence.create(tomorrow)
        try persistence.create(inside)
        try persistence.create(previous)
        try persistence.create(crossingEnd)
        try persistence.create(crossingStart)

        let result = try persistence.fetch(
            in: interval
        )

        #expect(
            result.map(\.id) == [
                crossingStart.id,
                inside.id,
                crossingEnd.id
            ]
        )

        let all = try persistence.fetchAll()

        #expect(all.count == 5)
    }
    
}
