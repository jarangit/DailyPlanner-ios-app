import Foundation
import SwiftData
import Testing

@testable import DailyPlanner

@MainActor
struct SchemaMigrationTests {

    @Test
    func migratesV1ToV2WithoutLosingData() throws {

        let directory = FileManager.default
            .temporaryDirectory
            .appendingPathComponent(
                UUID().uuidString,
                isDirectory: true
            )

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        defer {
            try? FileManager.default.removeItem(
                at: directory
            )
        }

        let url = directory
            .appendingPathComponent("Planner.store")

        let id = UUID()

        let start = Date(
            timeIntervalSince1970: 36000
        )

        let end = start.addingTimeInterval(3600)

        try createV1Database(
            at: url,
            id: id,
            start: start,
            end: end
        )

        let schema = Schema(
            versionedSchema: PlannerSchemaV2.self
        )

        let configuration = ModelConfiguration(
            schema: schema,
            url: url
        )

        let container = try ModelContainer(
            for: schema,
            migrationPlan: PlannerMigrationPlan.self,
            configurations: [configuration]
        )

        let context = ModelContext(container)

        let records = try context.fetch(
            FetchDescriptor<ActivityRecord>()
        )

        #expect(records.count == 1)

        let record = try #require(records.first)

        #expect(record.id == id)
        #expect(record.title == "Learn Swift")
        #expect(record.startTime == start)
        #expect(record.endTime == end)
        #expect(record.categoryRawValue == "personal")
        #expect(record.note == "Study SwiftData")

        #expect(record.createdAt == nil)
    }

    private func createV1Database(
        at url: URL,
        id: UUID,
        start: Date,
        end: Date
    ) throws {

        let schema = Schema(
            versionedSchema: PlannerSchemaV1.self
        )

        let configuration = ModelConfiguration(
            schema: schema,
            url: url
        )

        let container = try ModelContainer(
            for: schema,
            configurations: [configuration]
        )

        let context = ModelContext(container)

        let record = PlannerSchemaV1.ActivityRecord(
            id: id,
            title: "Learn Swift",
            startTime: start,
            endTime: end,
            categoryRawValue: "personal",
            note: "Study SwiftData"
        )

        context.insert(record)

        try context.save()
    }
    
    @Test
    func newRecordHasCreationDate() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let context = ModelContext(container)

        let start = Date.now

        let activity = Activity(
            title: "Learn Swift",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal
        )

        let before = Date.now

        let record = try ActivityMapper.makeRecord(
            from: activity
        )

        let after = Date.now

        context.insert(record)

        try context.save()

        let createdAt = try #require(
            record.createdAt
        )

        #expect(createdAt >= before)
        #expect(createdAt <= after)
    }
    
    
    @Test
    func updatePreservesCreationDate() throws {

        let start = Date(
            timeIntervalSince1970: 36000
        )

        let original = Activity(
            title: "Learn Swift",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal
        )

        let record = try ActivityMapper.makeRecord(
            from: original
        )

        let originalCreatedAt = try #require(
            record.createdAt
        )

        var updated = original

        updated.title = "Learn SwiftUI"

        try ActivityMapper.update(
            record,
            from: updated
        )

        #expect(record.title == "Learn SwiftUI")

        #expect(
            record.createdAt == originalCreatedAt
        )
    }
    
    @Test
    func updatingLegacyRecordPreservesNilCreationDate()
    throws {

        let start = Date(
            timeIntervalSince1970: 36000
        )

        let record = ActivityRecord(
            title: "Legacy activity",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            categoryRawValue: "personal",
            createdAt: nil
        )

        var activity = try ActivityMapper.makeActivity(
            from: record
        )

        activity.title = "Updated legacy activity"

        try ActivityMapper.update(
            record,
            from: activity
        )

        #expect(record.createdAt == nil)
    }
    
    
}

