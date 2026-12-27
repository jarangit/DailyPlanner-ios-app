import Foundation

struct Activity: Identifiable{
    let id: UUID
    var title: String
    var startTime: Date
    var endTime: Date
    var category: ActivityCategory
    var note: String?
    
    //    init
    init(
        id: UUID = UUID(),
        title: String,
        startTime: Date,
        endTime: Date,
        category:ActivityCategory,
        note:String? = nil,
    ){
        self.id = id
        self.title = title
        self.startTime = startTime
        self.endTime = endTime
        self.category = category
        self.note = note
    }
    
    // MARK: - Computed Properties
    var durationMinutes:Int{
        Int(endTime.timeIntervalSince(startTime) / 60)
    }
    
    var isValid: Bool {
        
        ActivityValidation.isTitleValid(title)
        && ActivityValidation.isTimeRangeValid(
            start: startTime,
            end: endTime
        )
        
    }
    
    //    medthods
    
    func isInProgress(at date: Date) -> Bool {
        isValid &&
        startTime <= date &&
        date < endTime
    }
    
    func isUpcoming(at date: Date) -> Bool {
        isValid &&
        startTime > date
    }
    
}
