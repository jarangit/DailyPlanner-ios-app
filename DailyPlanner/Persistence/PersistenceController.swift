import Foundation
import SwiftData

@MainActor
enum PersistenceController {

    static func makeContainer(
        inMemory: Bool = false,
        name: String = "DailyPlanner"
    ) throws -> ModelContainer {

        let schema = Schema(
            versionedSchema: PlannerSchemaV2.self
        )

        let configuration = ModelConfiguration(
            name,
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )

        #if DEBUG
        if !inMemory {
            print(
                "Database URL:",
                configuration.url.path
            )
        }
        #endif

        return try ModelContainer(
            for: schema,
            migrationPlan: PlannerMigrationPlan.self,
            configurations: [configuration]
        )
    }
}
