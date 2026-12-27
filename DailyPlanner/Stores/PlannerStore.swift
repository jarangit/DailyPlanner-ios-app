import Foundation
import Observation

@Observable
final class PlannerStore {
    private(set) var activities: [Activity]
    
    
    
    init(activities: [Activity] = []) {
        self.activities = activities
    }
    
    @discardableResult
    func addActivity(_ activity: Activity) -> Bool{
        
        guard activity.isValid else {
            return false
        }
        
        guard !activities.contains(where: {
            $0.id == activity.id
        }) else {
            return false
        }
        
        activities.append(activity)
        
        return true
    }
    
    
    @discardableResult
    func removeActivity(id: UUID) -> Bool{
        
        let previousCount = activities.count
        
        activities.removeAll{
            $0.id == id
        }
        
        return activities.count < previousCount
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
    
    @discardableResult
    func updateActivity(_ activity: Activity) -> Bool {
        
        guard activity.isValid else {
            return false
        }
        
        guard let index = activities.firstIndex(
            where: {$0.id == activity.id}
        ) else {
            return false
        }
        
        activities[index] = activity
        
        return true
    }
    
    
}
