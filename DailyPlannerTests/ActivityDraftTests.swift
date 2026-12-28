import Foundation
import Testing

@testable import DailyPlanner

struct ActivityDraftTests {

    @Test
    func detectsUnsavedChanges() {

        let mode = ActivityFormMode.create(
            date: Date()
        )

        let initial = ActivityDraft(mode: mode)

        var draft = initial

        #expect(draft == initial)

        draft.title = "Learn Swift"

        #expect(draft != initial)

        draft.title = initial.title

        #expect(draft == initial)
    }

    @Test
    func preservesIdentityAndNormalizesValues() {

        let original = Activity(
            title: "Learn Swift",
            startTime: Date(
                timeIntervalSince1970: 3600
            ),
            endTime: Date(
                timeIntervalSince1970: 7200
            ),
            category: .personal
        )

        var draft = ActivityDraft(
            mode: .edit(activity: original)
        )

        draft.title = "  Learn SwiftUI  "
        draft.note = "   "

        let updated = draft.makeActivity(
            id: original.id
        )

        #expect(updated.id == original.id)

        #expect(updated.title == "Learn SwiftUI")

        #expect(updated.note == nil)

        #expect(
            updated.startTime == original.startTime
        )

        #expect(
            updated.endTime == original.endTime
        )

        #expect(updated.category == original.category)
    }
}
