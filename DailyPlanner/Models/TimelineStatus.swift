import Foundation

enum TimelineStatus {
    
    case past
    case current
    case upcoming
    
    static func resolve(
        start:Date,
        end: Date,
        at date: Date
    ) -> TimelineStatus{
        
        if date >= end {
            return .past
        }
        
        if date >= start {
            return .current
        }
        
        return .upcoming
        
    }
    
  
}
