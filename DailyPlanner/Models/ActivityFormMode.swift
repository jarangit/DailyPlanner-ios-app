import Foundation

enum ActivityFormMode {
    
    case create(date:Date)
    case edit(activity: Activity)
    
    var navigationTitle: String {
        switch self {
        case .create:
            return "New activity"
        case .edit:
            return "Edit activity"
        }
    }
    
    var actionTitle: String {
        switch self{
        case .create:
            return "Add"
        case .edit:
            return "Save"
        }
    }
    
    var editingActivity: Activity? {
        
        guard case let .edit(activity) = self else {
            return nil
        }
        
        return activity
    }
}
