import Foundation
import SwiftData
import Testing

@testable import DailyPlanner

@MainActor
struct PersistenceDurabilityTests {

    @Test
    func crudSurvivesContainerRecreation() throws {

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
            try? FileManager.default.removeItem(at: directory)
        }

        let url = directory
            .appendingPathComponent("Planner.store")

        let date = Date(
            timeIntervalSince1970: 1_767_225_600
        )

        let day = try #require(
            CalendarDay(containing: date)
        )

        let start = day.start
            .addingTimeInterval(10 * 3600)

        let original = Activity(
            title: "Learn Swift",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal,
            note: "SwiftData practice"
        )

        // Container A: Create

        try withStore(at: url, date: date) { store in

            try #require(
                store.addActivity(original)
            )
        }

        // Container B: Read and Update

        try withStore(at: url, date: date) { store in

            #expect(store.activities.count == 1)

            let restored = try #require(
                store.activities.first
            )

            #expect(restored.id == original.id)
            #expect(restored.title == original.title)
            #expect(restored.startTime == original.startTime)
            #expect(restored.endTime == original.endTime)
            #expect(restored.category == original.category)
            #expect(restored.note == original.note)

            var updated = restored

            updated.title = "Learn SwiftUI"
            updated.category = .work
            updated.note = nil

            try #require(
                store.updateActivity(updated)
            )
        }

        // Container C: Read and Delete

        try withStore(at: url, date: date) { store in

            #expect(store.activities.count == 1)

            let restored = try #require(
                store.activities.first
            )

            #expect(restored.id == original.id)
            #expect(restored.title == "Learn SwiftUI")
            #expect(restored.category == .work)
            #expect(restored.note == nil)

            try #require(
                store.removeActivity(id: original.id)
            )
        }

        // Container D: Verify deletion

        try withStore(at: url, date: date) { store in

            #expect(store.activities.isEmpty)
        }
    }

    private func withStore(
        at url: URL,
        date: Date,
        _ body: (PlannerStore) throws -> Void
    ) throws {

        let container = try PersistenceController
            .makeContainer(storeURL: url)

        let persistence = ActivityPersistence(
            container: container
        )

        let store = try PlannerStore(
            persistence: persistence,
            date: date
        )

        try body(store)
    }
    
    
    
}

