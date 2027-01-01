import Foundation
import SwiftData

@MainActor
final class ActivityPersistence: ActivityPersisting {
    func fetch(in interval: DateInterval) throws -> [Activity] {
        let start = interval.start
        
        let end = interval.end
        
        guard start < end else {
            return []
        }
        
        let descriptor = FetchDescriptor<ActivityRecord>(
            predicate: #Predicate<ActivityRecord>{ record in
                
                record.startTime < end &&
                record.endTime > start
            },
            sortBy: [
                SortDescriptor(\.startTime)
            ]
        )
        
        let record = try context.fetch(descriptor)
        
        return try record.map { record in
            
            try ActivityMapper.makeActivity(from: record)
        }
    }
    
    
    private let context: ModelContext
    private let saveContext:
    @MainActor (ModelContext) throws -> Void
    
    init(
        container: ModelContainer,
        saveContext: @escaping
        @MainActor (ModelContext) throws -> Void = {
            try $0.save()
        }
    ) {
        
        let context = ModelContext(container)
        
        context.autosaveEnabled = false
        
        self.context = context
        self.saveContext = saveContext
    }
    
    func fetchAll() throws -> [Activity] {
        
        let descriptor = FetchDescriptor<ActivityRecord>(
            sortBy:[
                SortDescriptor(\.startTime)
            ]
        )
        
        let records = try context.fetch(descriptor)
        
        return try records.map{ record in
            
            try ActivityMapper.makeActivity(
                from: record
            )
        }
    }
    
    private func findRecord(
        id: UUID
    ) throws -> ActivityRecord? {
        
        var descriptor = FetchDescriptor<ActivityRecord>(
            predicate: #Predicate<ActivityRecord> { record in
                record.id == id
            }
        )
        
        descriptor.fetchLimit = 1
        
        return try context.fetch(descriptor).first
    }
    
    func fetch(
        id: UUID
    ) throws -> Activity? {
        
        guard let record = try findRecord(id: id) else {
            return nil
        }
        
        return try ActivityMapper.makeActivity(
            from: record
        )
    }
    
    func create(
        _ activity: Activity
    ) throws {
        
        guard try findRecord(id: activity.id) == nil else {
            throw ActivityPersistenceError
                .duplicateID(activity.id)
        }
        
        let record = try ActivityMapper.makeRecord(
            from: activity
        )
        
        context.insert(record)
        
        try saveChanges()
    }
    
    func update(
        _ activity: Activity
    ) throws {
        
        guard let record = try findRecord(id: activity.id) else {
            throw ActivityPersistenceError
                .activityNotFound(activity.id)
        }
        
        try ActivityMapper.update(record, from: activity)
        
        try saveChanges()
    }
    
    func delete(
        id: UUID
    ) throws {
        
        guard let record = try findRecord(id: id) else {
            throw ActivityPersistenceError
                .activityNotFound(id)
        }
        
        context.delete(record)
        
        try saveChanges()
    }
    
    private func saveChanges() throws {

        guard context.hasChanges else {
            return
        }

        do {

            try saveContext(context)

        } catch {

            context.rollback()

            throw error
        }
    }}
