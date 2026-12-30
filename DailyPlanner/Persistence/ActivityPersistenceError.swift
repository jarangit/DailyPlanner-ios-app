import Foundation

enum ActivityPersistenceError: LocalizedError, Equatable {
    
    case duplicateID(UUID)
    
    case activityNotFound(UUID)
    
    var errorDescription: String? {
        
        switch self {
            
        case .duplicateID:
            return "This activity already exists."
            
        case .activityNotFound:
            return "This activity could not be found."
        }
    }
}
