import Foundation

struct ActivityDraft: Equatable {
    
    
    var title: String
    var note: String
    var startTime: Date
    var endTime: Date
    var category: ActivityCategory
    
    init(mode: ActivityFormMode){
        
        switch mode {
            
        case .create(let date):
            
            let defaults = ActivityTimeDefaults.make(
                for: date
            )
            
            title = ""
            note = ""
            startTime = defaults.start
            endTime = defaults.end
            category = .personal
            
        case .edit(let activity):
            
            title = activity.title
            note = activity.note ?? ""
            startTime = activity.startTime
            endTime = activity.endTime
            category = activity.category
            
        }
    }
    
    func makeActivity(
        id: UUID = UUID()
    ) -> Activity {
        
        let normalizedTitle =
        ActivityValidation.normalizedTitle(title)
        
        let trimmedNote = note.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        return Activity(
            id: id,
            title: normalizedTitle,
            startTime: startTime,
            endTime: endTime,
            category: category,
            note: trimmedNote.isEmpty ? nil : trimmedNote
        )
    }
}
