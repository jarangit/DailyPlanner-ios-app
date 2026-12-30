import Foundation
import SwiftData
import Testing

@testable import DailyPlanner

@MainActor
struct PersistenceControllerTests {

    @Test
    func createsUsableInMemoryContainer() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let context = container.mainContext

        let start = Date()

        let record = ActivityRecord(
            title: "Learn Swift",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            categoryRawValue: "personal"
        )

        context.insert(record)

        try context.save()

        let records = try context.fetch(
            FetchDescriptor<ActivityRecord>()
        )

        #expect(records.count == 1)

        #expect(
            records.first?.title == "Learn Swift"
        )
    }

    @Test
    func inMemoryContainersAreIsolated() throws {

        let firstContainer = try PersistenceController
            .makeContainer(inMemory: true)

        let secondContainer = try PersistenceController
            .makeContainer(inMemory: true)

        let start = Date()

        firstContainer.mainContext.insert(
            ActivityRecord(
                title: "Test activity",
                startTime: start,
                endTime: start.addingTimeInterval(3600),
                categoryRawValue: "work"
            )
        )

        try firstContainer.mainContext.save()

        let records = try secondContainer.mainContext
            .fetch(
                FetchDescriptor<ActivityRecord>()
            )

        #expect(records.isEmpty)
    }
}
