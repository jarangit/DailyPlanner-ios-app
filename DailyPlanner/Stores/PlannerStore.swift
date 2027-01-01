import Foundation
import Observation

@MainActor
@Observable
final class PlannerStore {
    
    private(set) var activities: [Activity]
    
    private(set) var lastError: PlannerStoreError?
    
    private(set) var loadedDay: CalendarDay?
    
    private(set) var loadingError: String?
    
    @ObservationIgnored
    private let persistence: (any ActivityPersisting)?
    
    
    init(activities: [Activity] = []) {
        
        self.activities = activities
        self.persistence = nil
    }
    
    init(
        persistence: any ActivityPersisting
    ) throws {
        
        let fetched = try persistence.fetchAll()
        
        try ActivityIntegrityValidator.validate(fetched)
        
        self.persistence = persistence
        self.activities = fetched
    }
    
    init(
        persistence: any ActivityPersisting,
        date: Date
    ) throws {
        
        guard let day = CalendarDay(containing: date) else {
            throw PlannerStoreError.activitiesUnavailable
        }
        
        let fetched = try persistence.fetch(
            in: day.interval
        )
        
        try ActivityIntegrityValidator.validate(fetched)
        
        
        self.persistence = persistence
        self.activities = fetched
        self.loadedDay = day
    }
    
    @discardableResult
    func loadActivities(
        for date: Date
    ) -> Bool {
        
        guard let persistence else {
            return true
        }
        
        
        do {
            
            guard let day = CalendarDay(containing: date) else {
                throw PlannerStoreError.activitiesUnavailable
            }
            
            let fetched = try persistence.fetch(
                in: day.interval
            )
            
            try ActivityIntegrityValidator.validate(fetched)
            
            activities = fetched
            loadedDay = day
            loadingError = nil
            
            return true
        } catch {
            
            #if DEBUG
            print("Activity loading failed:", error)
            #endif
            
            loadingError = PlannerStoreError.activitiesUnavailable
                .localizedDescription
            
            return false
        }
    }
    
    @discardableResult
    func ensureActivitiesLoaded(
        for date: Date
    ) -> Bool {
        
        guard persistence != nil else {
            return true
        }
        
        guard let day = CalendarDay(containing: date) else {
            loadingError = PlannerStoreError
                .activitiesUnavailable
                .localizedDescription

            return false
        }
        
        if loadedDay == day && loadingError == nil {
            return true
        }
        
        return loadActivities(for: date)
    }
    
    func conflictingActivity(
        start: Date,
        end: Date,
        excludingID: UUID? = nil
    ) -> Activity? {
        
        activities.first { activity in
            
            guard activity.id != excludingID else {
                return false
            }
            
            return ActivityValidation.overlaps(
                start: start,
                end: end,
                otherStart: activity.startTime,
                otherEnd: activity.endTime
            )
        }
    }
    
    @discardableResult
    func addActivity(_ activity: Activity) -> Bool{
        
        lastError = nil
        
        guard loadingError == nil else {
            return fail(.activitiesUnavailable)
        }
        
        guard activity.isValid else {
            return fail(.invalidActivity)
        }
        
        guard isWithinLoadedScope(activity) else {
            
            return fail(.outsideLoadedDay)
        }
        
        guard !activities.contains(where: {
            $0.id == activity.id
        }) else {
            return fail(.duplicateActivity)
        }
        
        guard conflictingActivity(
            start: activity.startTime,
            end: activity.endTime
        ) == nil else {
            return fail(.overlappingActivity)
        }
        
            
        do {
            
            try persistence?.create(activity)
            
        } catch {
            
            return handlePersistenceFailure(error)
            
        }
        
        activities.append(activity)
        
        return true
    }
    
    
    @discardableResult
    func removeActivity(id: UUID) -> Bool{
        
        lastError = nil
        
        guard loadingError == nil else {
            return fail(.activitiesUnavailable)
        }
        
        guard activities.contains(where: {
            $0.id == id
        }) else {
            return fail(.activityNotFound)
        }
        do {
            
            try persistence?.delete(id: id)
            
        } catch {
            
            return handlePersistenceFailure(error)
        }
        activities.removeAll{
            $0.id == id
        }
        
        return true
    }
    
    func currentActivity(at date: Date) -> Activity?{
        activities
            .filter{
                $0.isInProgress(at: date)
            }
            .sorted{
                $0.startTime < $1.startTime
            }
            .first
    }
    
    
    func nextActivity(at date: Date) -> Activity? {
        activities
            .filter{
                Calendar.current.isDate(
                    $0.startTime,
                    inSameDayAs: date
                ) &&
                $0.isUpcoming(at: date)
            }
            .sorted{
                $0.startTime < $1.startTime
            }
            .first
    }
    
    @discardableResult
    func updateActivity(_ activity: Activity) -> Bool {
        
        lastError = nil
        
        guard loadingError == nil else {
            return fail(.activitiesUnavailable)
        }
        
        guard activity.isValid else {
            return fail(.invalidActivity)
        }
        
        guard let index = activities.firstIndex(
            where: {$0.id == activity.id}
        ) else {
            return fail(.activityNotFound)
        }
        
        guard isWithinLoadedScope(activity) else {
            
            return fail(.outsideLoadedDay)
        }
        
        
        guard conflictingActivity(
            start: activity.startTime,
            end: activity.endTime,
            excludingID: activity.id
        ) == nil else {
            return fail(.overlappingActivity)
        }
        
        do {
            
            try persistence?.update(activity)
            
        } catch {
            
            return handlePersistenceFailure(error)
        }
        
        activities[index] = activity
        
        return true
    }
    
    private func fail(
        _ error: PlannerStoreError
    ) -> Bool {
        
        lastError = error
        
        return false
    }
    
    private func handlePersistenceFailure(
        _ error: Error
    ) -> Bool {
        
#if DEBUG
        print("Persistence error", error)
#endif
        
        return fail(.persistenceFailure)
    }
    
    private func isWithinLoadedScope(
        _ activity: Activity
    ) -> Bool {
        
        guard let loadedDay else {
            return true
        }
        
        return activity.startTime >= loadedDay.start
        && activity.endTime <= loadedDay.end
    }
    
    
}
