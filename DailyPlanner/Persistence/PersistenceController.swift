import SwiftData
import Foundation

@MainActor
enum PersistenceController {
    
    static func makeContainer(
        inMemory: Bool = false,
        name: String = "DailyPlanner"
    ) throws -> ModelContainer {
        
        let schema = Schema([
            ActivityRecord.self
        ])
        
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
            configurations: [configuration]
        )
        
    }
}
