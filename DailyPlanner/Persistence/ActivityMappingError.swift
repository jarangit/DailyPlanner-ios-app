import Foundation

enum ActivityMappingError: Error , Equatable {
    
    case unknownCategory(String)
    
    case invalidActivity(UUID)
    
    case identityMismatch
}
