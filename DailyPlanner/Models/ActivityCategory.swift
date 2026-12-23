import Foundation

enum ActivityCategory: String, CaseIterable, Identifiable {
    
    case work
    case personal
    case health
    
    var id: String {
        rawValue
    }
    
    var displayName: String {
        switch self {
        case .work:
            return "Work"
        case .personal:
            return "Personal"
        case .health:
            return "Health"
            
        }
    }
    
    var iconName: String{
        switch self {
        case .work:
            return "briefcase"
        case .personal:
            return "person"
        case .health:
            return "heart"
        }
    }
    
}
