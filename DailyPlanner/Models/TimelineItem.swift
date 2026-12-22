import Foundation

enum TimelineItem: Identifiable {
    
    case activity(Activity)
    case freeTime(start:Date, end:Date)
    
    var id: String {
        switch self {
        case .activity(let activity):
            return activity.id.uuidString
            
        case .freeTime(let start, let end):
            return "free-\(start.timeIntervalSince1970)-\(end.timeIntervalSince1970)"
        }
    }
    
    var startTime: Date {
        switch self {
        case .activity(let activity):
            return activity.startTime
            
        case .freeTime(let start, _):
            return start
        }
    }
    
    var endTime: Date {
        
        switch self {
            
        case .activity(let activity):
            return activity.endTime
            
        case .freeTime(_, let end):
            return end
        }
    }
    
    var freeTimeInterval: DateInterval? {
        
        guard case let .freeTime(start, end) = self else {
            return nil
        }
        
        guard end > start else {
            return nil
        }
        
        return DateInterval(
            start: start,
            end: end
        )
    }
    
    //    func
    func status(at date: Date) -> TimelineStatus {
        
        TimelineStatus.resolve(
            start: startTime,
            end: endTime,
            at: date
        )
    }
    
}
