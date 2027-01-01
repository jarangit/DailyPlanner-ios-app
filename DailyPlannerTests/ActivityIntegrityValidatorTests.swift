import Foundation
import Testing

@testable import DailyPlanner

struct ActivityIntegrityValidatorTests {

    private func makeActivity(
        start: Double = 3600,
        duration: Double = 3600
    ) -> Activity {

        Activity(
            title: "Learn Swift",
            startTime: Date(
                timeIntervalSince1970: start
            ),
            endTime: Date(
                timeIntervalSince1970: start + duration
            ),
            category: .personal
        )
    }

    @Test
    func acceptsEmptySchedule() throws {

        try ActivityIntegrityValidator.validate([])
    }

    @Test
    func acceptsAdjacentActivities() throws {

        let first = makeActivity(start: 3600)
        let second = makeActivity(start: 7200)

        try ActivityIntegrityValidator.validate([
            second,
            first
        ])
    }

    @Test
    func rejectsInvalidActivity() {

        let invalid = makeActivity(duration: 0)

        #expect(
            throws: ActivityIntegrityError
                .invalidActivity(invalid.id)
        ) {

            try ActivityIntegrityValidator.validate([
                invalid
            ])
        }
    }

    @Test
    func rejectsDuplicateIdentity() {

        let activity = makeActivity()

        #expect(
            throws: ActivityIntegrityError
                .duplicateID(activity.id)
        ) {

            try ActivityIntegrityValidator.validate([
                activity,
                activity
            ])
        }
    }

    @Test
    func rejectsOverlappingActivities() {

        let first = makeActivity(start: 3600)
        let second = makeActivity(start: 5400)

        #expect(
            throws: ActivityIntegrityError
                .overlappingActivities(
                    first.id,
                    second.id
                )
        ) {

            try ActivityIntegrityValidator.validate([
                first,
                second
            ])
        }
    }
    
    
    
    
    
}
