//
//import SwiftUI
//import SwiftData
//
//@main
//@MainActor
//struct DailyPlannerApp: App {
//    
//    private struct Dependencies {
//        
//        let container: ModelContainer
//        
//        let store: PlannerStore
//    }
//    
//    private let startupResult: Result<Dependencies, Error>
//    
//    @State private var bootstrap = AppBootstrap()
//    
//    init(){
//        
//        startupResult = Result {
//            
//            let container = try PersistenceController
//                .makeContainer()
//            
//            let persistence = ActivityPersistence(container: container)
//            
//            let store = try PlannerStore(
//                persistence:  persistence,
//                date: Date()
//            )
//            
//            return Dependencies(container: container, store: store)
//        }
//    }
//    
//    var body: some Scene {
//        WindowGroup {
//            
//            switch startupResult {
//            case .success(let dependencies):
//                ContentView()
//                    .environment(dependencies.store)
//                    .modelContainer(dependencies.container)
//            case .failure:
//                ContentUnavailableView(
//                    "Unable to open planner",
//                    systemImage: "externaldrive.badge.exclamationmark",
//                    description: Text(
//                        "Your storage couldn't be opened. Please restart the app."
//                    )
//                )
//            }
//            
//        }
//    }
//}

import SwiftUI
import SwiftData

@main
@MainActor
struct DailyPlannerApp: App {

    @State private var bootstrap = AppBootstrap()

    var body: some Scene {

        WindowGroup {

            Group {

                switch bootstrap.state {

                case .idle, .loading:

                    ProgressView(
                        "Opening your planner..."
                    )

                case .ready(let dependencies):

                    ContentView()
                        .environment(dependencies.store)
                        .modelContainer(
                            dependencies.container
                        )

                case .failed(let message):

                    ContentUnavailableView {

                        Label(
                            "Unable to open planner",
                            systemImage:
                                "externaldrive.badge.exclamationmark"
                        )

                    } description: {

                        Text(message)

                    } actions: {

                        Button("Try again") {
                            bootstrap.start()
                        }
                    }
                }
            }
            .task {
                bootstrap.start()
            }
        }
    }
}
