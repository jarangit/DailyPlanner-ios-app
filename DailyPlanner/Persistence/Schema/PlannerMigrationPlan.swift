import SwiftData

enum PlannerMigrationPlan: SchemaMigrationPlan {

    static var schemas: [any VersionedSchema.Type] {
        [
            PlannerSchemaV1.self,
            PlannerSchemaV2.self
        ]
    }

    static var stages: [MigrationStage] {
        [
            migrateV1toV2
        ]
    }

    static let migrateV1toV2 =
        MigrationStage.lightweight(
            fromVersion: PlannerSchemaV1.self,
            toVersion: PlannerSchemaV2.self
        )
}
