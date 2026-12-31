import Foundation

struct CalendarDay: Equatable {
    
    let start: Date
    let end: Date
    
    init(
        containing date: Date,
        calender: Calendar = .current
    ){
        
        let start = calender.startOfDay(for: date)
        
        self.start = start
        
        self.end = calender.date(
            byAdding: .day,
            value: 1,
            to: start
        )!
    }
    
    var interval: DateInterval {
        
        DateInterval(
            start: start,
            end: end
        )
    }
    
    func contains(_ date: Date) -> Bool {
        
        start <= date && date < end
    }
    
    func overlaps(
        start: Date,
        end: Date
    ) -> Bool {
        
        ActivityValidation.overlaps(
            start: start,
            end: end,
            otherStart: self.start,
            otherEnd: self.end
        )
    }
}
