import Foundation

struct CalendarDay: Equatable {
    
    let start: Date
    let end: Date
    
    init?(
        containing date: Date,
        calendar: Calendar = .current
    ) {

        guard let interval = calendar.dateInterval(
            of: .day,
            for: date
        ), interval.end > interval.start else {
            return nil
        }

        self.start = interval.start
        self.end = interval.end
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
