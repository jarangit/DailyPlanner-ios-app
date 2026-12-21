import Foundation
import Testing

@testable import DailyPlanner

struct TimelineStatusTests {
    
    @Test
    func resolvesStatusAtTimeBoundaries(){
        
        let start = Date(
            timeIntervalSince1970: 3600
        )
        
        let end = start.addingTimeInterval(3600)
        
        #expect(
            TimelineStatus.resolve(
                start: start,
                end: end,
                at: start.addingTimeInterval(-1)
            ) == .upcoming
        )
        #expect(
            TimelineStatus.resolve(
                start: start,
                end: end,
                at: start
            ) == .current
        )
        
        #expect(
            TimelineStatus.resolve(
                start: start,
                end: end,
                at: end.addingTimeInterval(-1)
            ) == .current
        )
        
        #expect(
            TimelineStatus.resolve(
                start: start,
                end: end,
                at: end
            ) == .past
        )
    }
}
