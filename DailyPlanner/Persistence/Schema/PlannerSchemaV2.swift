import Foundation
import SwiftData

enum PlannerSchemaV2: VersionedSchema {

    static var versionIdentifier: Schema.Version {
        Schema.Version(2, 0, 0)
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

        var createdAt: Date?

        init(
            id: UUID = UUID(),
            title: String,
            startTime: Date,
            endTime: Date,
            categoryRawValue: String,
            note: String? = nil,
            createdAt: Date? = .now
        ) {
            self.id = id
            self.title = title
            self.startTime = startTime
            self.endTime = endTime
            self.categoryRawValue = categoryRawValue
            self.note = note
            self.createdAt = createdAt
        }
    }
}
