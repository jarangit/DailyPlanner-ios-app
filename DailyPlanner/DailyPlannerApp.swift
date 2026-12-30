
import SwiftUI
import SwiftData

@main
struct DailyPlannerApp: App {
    @State private var store = PlannerStore(
        activities: ActivitySampleData.makeActivities(
            for: Date()
        )
    )
    
    private let containerResult: Result<ModelContainer, Error>
    
    init(){
        containerResult = Result {
            try PersistenceController.makeContainer()
        }
    }
    var body: some Scene {
        WindowGroup {
            
            switch containerResult {
            case .success(let container):
                ContentView()
                    .environment(store)
                    .modelContainer(container)
            case .failure(let failure):
                ContentUnavailableView(
                    "Unable to open planner",
                    systemImage: "externaldrive.badge.exclamationmark",
                    description: Text(
                        "Your storage couldn't be opened. Please restart the app."
                    )
                )
            }
            
        }
    }
}
