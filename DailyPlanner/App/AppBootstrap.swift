import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class AppBootstrap {
    
    
    struct Dependencies {
        
        let container: ModelContainer
        let store: PlannerStore
    }
    
    enum State {
        
        case idle
        case loading
        case ready(Dependencies)
        case failed(String)
    }
    
    private(set) var state: State = .idle
    
    @ObservationIgnored
    private let makeContainer:
    @MainActor () throws -> ModelContainer
    
    init(
        makeContainer: @escaping
        @MainActor () throws -> ModelContainer = {
            try PersistenceController.makeContainer()
        }
    ) {
        
        self.makeContainer = makeContainer
    }
    
    func start(
        at date: Date = .now
    ) {
        
        switch state {
            
        case .loading, .ready:
            return
            
        case .idle, .failed:
            break
        }
        
        state = .loading
        
        do {
            
            let container = try makeContainer()
            
            let persistence = ActivityPersistence(
                container: container
            )
            
            let store = try PlannerStore(
                persistence: persistence,
                date: date
            )
            
            state = .ready(
                Dependencies(
                    container: container,
                    store: store
                )
            )
            
        } catch {
            
#if DEBUG
            print("Startup failed:", error)
#endif
            
            state = .failed(
                "Your planner couldn't be opened. Please try again."
            )
        }
    }
}
