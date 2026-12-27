import Foundation

enum ActivityValidation {
    
    
    static func normalizedTitle(
        _ title: String
    ) -> String{
        
        title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
    }
    
    
    static func isTitleValid(
        _ title: String
    ) -> Bool{
        
        !normalizedTitle(title).isEmpty
        
    }
    
    
    static func isTimeRangeValid(
        start: Date,
        end: Date
    ) -> Bool{
        
        end.timeIntervalSince(start) >= 60
        
    }
    
    
    static func isWithinPlanningWindow(
        start: Date,
        end: Date,
        dayStart: Date,
        dayEnd: Date
        
    ) -> Bool {
        
        isTimeRangeValid(start: start, end: end)
        && start >= dayStart
        && end <= dayEnd
        
    }
    
    static func overlaps(
        start: Date,
        end: Date,
        otherStart: Date,
        otherEnd: Date
    ) -> Bool {
        
        guard start < end ,
              otherStart < otherEnd else {
            return false
        }
        
        return start < otherEnd &&
        otherStart < end
    }
    
    
    
}
