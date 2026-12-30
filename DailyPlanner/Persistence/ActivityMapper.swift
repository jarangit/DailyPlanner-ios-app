import Foundation

enum ActivityMapper {
    
    static func makeRecord(
        from activity: Activity
    ) throws -> ActivityRecord {
        
        guard activity.isValid else {
            throw ActivityMappingError
                .invalidActivity(activity.id)
        }
        
        return ActivityRecord(
            id: activity.id,
            title: activity.title,
            startTime: activity.startTime,
            endTime: activity.endTime,
            categoryRawValue: activity.category.rawValue,
            note: activity.note
        )
    }
    
    static func makeActivity(
        from record: ActivityRecord
    ) throws -> Activity {
        
        guard let category = ActivityCategory(
            rawValue: record.categoryRawValue
        ) else {
            throw ActivityMappingError
                .unknownCategory(record.categoryRawValue)
        }
        
        let activity = Activity(
            id: record.id,
            title: record.title,
            startTime: record.startTime,
            endTime: record.endTime,
            category: category,
            note: record.note
        )
        
        guard activity.isValid else {
            throw ActivityMappingError
                .invalidActivity(record.id)
        }
        
        return activity
        
    }
    
    static func update(
        _ record: ActivityRecord,
        from activity: Activity
    ) throws {
        
        guard record.id == activity.id else {
            throw ActivityMappingError.identityMismatch
        }
        
        guard activity.isValid else {
            throw ActivityMappingError
                .invalidActivity(activity.id)
        }
        
        record.title = activity.title
        record.startTime = activity.startTime
        record.endTime = activity.endTime
        record.categoryRawValue = activity.category.rawValue
        record.note = activity.note
    }
}
