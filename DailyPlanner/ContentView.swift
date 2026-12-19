//
//  ContentView.swift
//  DailyPlanner
//
//  Created by Jaran Donchaaim on 15/12/2569 BE.
//

import SwiftUI

struct ContentView: View {
    
    let activities: [Activity]
    let now: Date
    
    init(
        activities: [Activity]? = nil,
        now: Date = Date()
    ){
        self.now = now
        self.activities = activities ?? ActivitySampleData.makeActivities(for: now)
    }
    
    var sortedActivities: [Activity] {
        activities.sorted {
            $0.startTime < $1.startTime
        }
    }
    
    var nextActivity: Activity? {
        sortedActivities.first {
            $0.isUpcoming(at: now)
        }
    }
    // MARK: - Planning Window
    
    private var dayStart: Date {
        Calendar.current.date(
            bySettingHour: 8,
            minute: 0,
            second: 0,
            of: now
        ) ?? now
    }
    
    private var dayEnd: Date {
        Calendar.current.date(
            bySettingHour: 20,
            minute: 0,
            second: 0,
            of: now
        ) ?? now
    }
    
    private var timelineItems: [TimelineItem] {
        TimelineBuilder.build(
            activities: activities,
            from: dayStart,
            to: dayEnd
        )
    }
    
    
    var body: some View {
        ZStack{
            Color.orange.opacity(0.025).ignoresSafeArea()
            ScrollView{
                VStack (alignment: .leading, spacing: 24){
                    
                    TodayHeader(
                        date: now,
                        onAdd: {
                            print("Add activity tapped")
                        }
                    )
                    
                    
                    //        card
                    UpNextCard(
                        activity: nextActivity,
                        now: now
                    )
                    
                    //                    timeline
                    DailyTimelineView(
                        items: timelineItems
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                
            }
        }
    }
}

#Preview("Morning") {
    let date = Calendar.current.date(
        bySettingHour: 9,
        minute: 30,
        second: 0,
        of: Date()
    ) ?? Date()
    
    ContentView(now: date)
}

#Preview("Evening") {
    let date = Calendar.current.date(
        bySettingHour: 20,
        minute: 0,
        second: 0,
        of: Date()
    ) ?? Date()
    
    ContentView(now: date)
}
