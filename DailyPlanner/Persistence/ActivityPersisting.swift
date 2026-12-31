
import Foundation

@MainActor
protocol ActivityPersisting {
    
    func fetchAll() throws -> [Activity]
    
    func fetch(
        in interval: DateInterval
    ) throws -> [Activity]
    
    func create(_ activity: Activity) throws
    
    func update(_ activity: Activity) throws
    
    func delete(id: UUID) throws
    
    
}
