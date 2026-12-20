import Foundation
import Observation

@Observable
final class PlannerStore {
    private(set) var activities: [Activity]
    
    init(activities: [Activity] = []) {
        self.activities = activities
    }
    
    func addActivity(_ activity: Activity){
        activities.append(activity)
    }
    
    func toggleCompletion(id: UUID) {
        guard let index = activities.firstIndex(
            where: {$0.id == id}
        ) else {
            return
        }
        
        activities[index].isCompleted.toggle()
    }
    
    func removeActivity(id: UUID){
        activities.removeAll{
            $0.id == id
        }
    }
}
