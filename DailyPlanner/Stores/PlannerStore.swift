import Foundation
import Observation

@Observable
final class PlannerStore {
    private(set) var activities: [Activity]
    
    var completedCount: Int {
        activities.filter{
            $0.isCompleted
        }.count
    }
    
    var remainingCount: Int {
        activities.count - completedCount
    }
    
    var progress: Double {
        guard !activities.isEmpty else {
            return 0
        }
        
        return Double(completedCount) / Double(activities.count)
    }
    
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
    
    func currentActivity(at date: Date) -> Activity?{
        activities
            .filter{
                $0.isInProgress(at: date)
            }
            .sorted{
                $0.startTime < $1.startTime
            }
            .first
    }
    
    func nextActivity(at date: Date) -> Activity? {
        activities
            .filter{
                Calendar.current.isDate(
                    $0.startTime,
                    inSameDayAs: date
                ) &&
                $0.isUpcoming(at: date)
            }
            .sorted{
                $0.startTime < $1.startTime
            }
            .first
    }
    
    
}
