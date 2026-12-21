//
//  ContentView.swift
//  DailyPlanner
//
//  Created by Jaran Donchaaim on 15/12/2569 BE.
//

import SwiftUI

struct TodayDashboard: View {
    
    @Environment(PlannerStore.self)
    private var store
    
    let now: Date
    
    init(
        now: Date = Date()
    ) {
        self.now = now
    }
    
  
    private var currentActivity: Activity? {
        store.currentActivity(at: now)
    }
    
    private var nextActivity: Activity? {
        store.nextActivity(at: now)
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
            activities: store.activities,
            from: dayStart,
            to: dayEnd
        )
    }
    
    var body: some View {
        ZStack {
            AppColors.canvas.ignoresSafeArea()
            ScrollView {
                VStack(
                    alignment: .leading,
                    spacing: AppSpacing.sectionSpacing
                ) {
                    
                    TodayHeader(
                        date: now,
                        onAdd: {
                            print("Add activity tapped")
                        }
                    )
                    
//                    current activity
                    if let currentActivity {
                        CurrentActivityCard(
                            activity: currentActivity,
                            now: now
                        )
                    }
                    
                    //        card
                    UpNextCard(
                        activity: nextActivity,
                        now: now
                    )
                    
                    //                    progress view
                    ActivityProgressView(
                        completed: store.completedCount, total: store.activities.count
                    )
                    
                    //                    timeline
                    DailyTimelineView(
                        items: timelineItems
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(AppSpacing.screenPadding)
                
            }
        }
    }
}

#Preview("Morning") {
    let date =
    Calendar.current.date(
        bySettingHour: 8,
        minute: 30,
        second: 0,
        of: Date()
    ) ?? Date()
    
    TodayDashboard(now: date)
        .environment(PlannerStore(
            activities: ActivitySampleData.makeActivities(for: date)
        ))
}

#Preview("Evening") {
    let date =
    Calendar.current.date(
        bySettingHour: 20,
        minute: 0,
        second: 0,
        of: Date()
    ) ?? Date()
    
    TodayDashboard(now: date)
        .environment(PlannerStore(
            activities: ActivitySampleData.makeActivities(for: date)
        ))
    
}
