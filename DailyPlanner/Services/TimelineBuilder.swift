import Foundation

enum TimelineBuilder {
    static func build (
        activities: [Activity],
        from dayStart: Date,
        to dayEnd: Date
    ) -> [TimelineItem] {
        guard dayEnd > dayStart else {
            return []
        }
        
        let sortedActivities = activities
            .filter {
                $0.isValid &&
                $0.endTime > dayStart &&
                $0.startTime < dayEnd
            }
            .sorted {
                $0.startTime < $1.startTime
            }
        
        var items: [TimelineItem] = []
        var cursor = dayStart
        
        for activity in sortedActivities {
            let start = max(
                activity.startTime,
                dayStart
            )
            
            let end  = min (
                activity.endTime,
                dayEnd
            )
            
            if start > cursor {
                items.append(
                    .freeTime(start: cursor, end: start)
                )
            }
            
            items.append(.activity(activity))
            
            cursor = max(cursor,end)
        }
        
        if cursor < dayEnd {
            items.append(
                .freeTime(start: cursor, end: dayEnd)
            )
        }
        
        return items
    }
    
    static func currentFreeTime(
        in items: [TimelineItem],
        at date: Date
    ) -> DateInterval? {
        
        items
            .compactMap {  item in
                item.freetimeInternal
            }
            .first { interval in
                interval.start <= date &&
                date < interval.end
            }
        
    }
}
