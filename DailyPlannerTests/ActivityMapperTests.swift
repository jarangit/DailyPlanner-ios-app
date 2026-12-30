import Foundation
import Testing

@testable import DailyPlanner

@MainActor
struct ActivityMapperTests {

    private func makeActivity() -> Activity {

        let start = Date(
            timeIntervalSince1970: 3600
        )

        return Activity(
            title: "Learn Swift",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal,
            note: "Study SwiftData"
        )
    }
    
    @Test
    func preservesActivityDuringRoundTrip() throws {

        let original = makeActivity()

        let record = try ActivityMapper
            .makeRecord(from: original)

        let restored = try ActivityMapper
            .makeActivity(from: record)

        #expect(restored.id == original.id)
        #expect(restored.title == original.title)
        #expect(restored.startTime == original.startTime)
        #expect(restored.endTime == original.endTime)
        #expect(restored.category == original.category)
        #expect(restored.note == original.note)
    }
    
    @Test
    func rejectsUnknownCategory() throws {

        let record = try ActivityMapper
            .makeRecord(from: makeActivity())

        record.categoryRawValue = "unknown"

        #expect(
            throws: ActivityMappingError
                .unknownCategory("unknown")
        ) {
            try ActivityMapper.makeActivity(
                from: record
            )
        }
    }
    
    @Test
    func rejectsInvalidActivity() {

        var activity = makeActivity()

        activity.title = "   "

        #expect(
            throws: ActivityMappingError
                .invalidActivity(activity.id)
        ) {
            try ActivityMapper.makeRecord(
                from: activity
            )
        }
    }
    
    @Test
    func updatesRecordWithoutChangingIdentity() throws {

        let original = makeActivity()

        let record = try ActivityMapper
            .makeRecord(from: original)

        var updated = original

        updated.title = "Study SwiftUI"
        updated.endTime = updated.endTime
            .addingTimeInterval(1800)
        updated.category = .work
        updated.note = nil

        try ActivityMapper.update(
            record,
            from: updated
        )

        #expect(record.id == original.id)
        #expect(record.title == "Study SwiftUI")
        #expect(record.endTime == updated.endTime)
        #expect(record.categoryRawValue == "work")
        #expect(record.note == nil)
    }
    
    @Test
    func rejectsIdentityMismatch() throws {

        let original = makeActivity()

        let record = try ActivityMapper
            .makeRecord(from: original)

        var anotherActivity = makeActivity()

        anotherActivity.title = "Another activity"

        #expect(
            throws: ActivityMappingError.identityMismatch
        ) {
            try ActivityMapper.update(
                record,
                from: anotherActivity
            )
        }

        #expect(record.id == original.id)
        #expect(record.title == original.title)
    }
    
    @Test
    func rejectsInvalidRecord() throws {

        let record = try ActivityMapper
            .makeRecord(from: makeActivity())

        record.endTime = record.startTime

        #expect(
            throws: ActivityMappingError
                .invalidActivity(record.id)
        ) {
            try ActivityMapper.makeActivity(
                from: record
            )
        }
    }
    
    @Test
    func invalidUpdateDoesNotMutateRecord() throws {

        let original = makeActivity()

        let record = try ActivityMapper
            .makeRecord(from: original)

        var updated = original

        updated.title = "Invalid update"
        updated.endTime = updated.startTime

        #expect(
            throws: ActivityMappingError
                .invalidActivity(original.id)
        ) {
            try ActivityMapper.update(
                record,
                from: updated
            )
        }

        #expect(record.title == original.title)
        #expect(record.endTime == original.endTime)
    }
}
