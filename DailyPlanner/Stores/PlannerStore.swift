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
