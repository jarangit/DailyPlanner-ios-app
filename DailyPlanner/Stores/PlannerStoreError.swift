import Foundation

enum PlannerStoreError: LocalizedError {
    
    case invalidActivity
    case duplicateActivity
    case activityNotFound
    case overlappingActivity
    case persistenceFailure
    
    var errorDescription: String? {
        
        switch self {
            
        case .invalidActivity:
            return "Check your activity details."
            
        case .duplicateActivity:
            return "This activity already exists."
            
        case .activityNotFound:
            return "This activity is no longer available."
            
        case .overlappingActivity:
            return "This time overlaps with another activity."
            
        case .persistenceFailure:
            return "Your changes couldn't be saved. Please try again."
        }
    }
    
}
