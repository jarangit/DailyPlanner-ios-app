
import Foundation

enum ActivityIntegrityError: Error, Equatable {
    
    case invalidActivity(UUID)
    case duplicateID(UUID)
    case overlappingActivities(UUID, UUID)
}

enum ActivityIntegrityValidator {
    
    static func validate(
        _ activities: [Activity]
    ) throws {
        
        
        var seenIDs = Set<UUID>()
        
        for activity in activities {
            
            let activityId = activity.id
            
            guard activity.isValid else {
                throw ActivityIntegrityError
                    .invalidActivity(activityId)
            }
            
            guard seenIDs.insert(activity.id).inserted else {
                throw ActivityIntegrityError
                    .duplicateID(activityId)
            }
        }
        
        let sorted = activities.sorted {
            $0.startTime < $1.startTime
        }
        
        for (previous, current) in zip(
            sorted,
            sorted.dropFirst()
        ){
            
            guard previous.endTime <= current.startTime else {
                
                throw ActivityIntegrityError
                    .overlappingActivities(
                        previous.id,
                        current.id
                    )
            }
        }
    }
}
