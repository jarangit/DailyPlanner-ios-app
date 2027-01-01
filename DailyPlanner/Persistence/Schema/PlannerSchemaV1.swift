import Foundation
import SwiftData

enum PlannerSchemaV1: VersionedSchema {

    static var versionIdentifier: Schema.Version {
        Schema.Version(1, 0, 0)
    }

    static var models: [any PersistentModel.Type] {
        [ActivityRecord.self]
    }

    @Model
    final class ActivityRecord {

        @Attribute(.unique)
        var id: UUID

        var title: String

        var startTime: Date

        var endTime: Date

        var categoryRawValue: String

        var note: String?

        init(
            id: UUID = UUID(),
            title: String,
            startTime: Date,
            endTime: Date,
            categoryRawValue: String,
            note: String? = nil
        ) {
            self.id = id
            self.title = title
            self.startTime = startTime
            self.endTime = endTime
            self.categoryRawValue = categoryRawValue
            self.note = note
        }
    }
}
