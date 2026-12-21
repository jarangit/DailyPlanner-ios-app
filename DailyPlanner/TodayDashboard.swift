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
    
    private var currentFreeTime: DateInterval? {
        
        TimelineBuilder.currentFreeTime(
            in: timelineItems,
            at: now
        )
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
            bySettingHour: 23,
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
                    } else if let currentFreeTime {
                        FreeTimeCard (
                            interval: currentFreeTime, now: now
                        )
                    }
                    
                    //        card
                    UpNextCard(
                        activity: nextActivity,
                        now: now
                    )
                    
                    //                    progress view
                    ActivityProgressView(
                        completed: store.completedCount,
                        total: store.activities.count
                    )
                    
                    //                    timeline
                    DailyTimelineView(
                        items: timelineItems,
                        now: now
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(AppSpacing.screenPadding)
                
            }
        }
    }
}

private enum TodayDashboardPreviewData {
    static func date(hour: Int, minute: Int = 0) -> Date {
        Calendar.current.date(
            bySettingHour: hour,
            minute: minute,
            second: 0,
            of: Date()
        ) ?? Date()
    }
    
    static func dashboard(
        at date: Date,
        activities: [Activity]
    ) -> some View {
        TodayDashboard(now: date)
            .environment(PlannerStore(activities: activities))
    }
}

#Preview("กำลังทำกิจกรรม") {
    let date = TodayDashboardPreviewData.date(hour: 8, minute: 30)
    
    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: ActivitySampleData.makeActivities(for: date)
    )
}

#Preview("ช่วงว่างก่อนกิจกรรมถัดไป") {
    let date = TodayDashboardPreviewData.date(hour: 9, minute: 30)
    
    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: ActivitySampleData.makeActivities(for: date)
    )
}

#Preview("จบวันแล้ว") {
    let date = TodayDashboardPreviewData.date(hour: 20)
    
    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: ActivitySampleData.makeActivities(for: date)
    )
}

#Preview("ไม่มีข้อมูลกิจกรรม") {
    let date = TodayDashboardPreviewData.date(hour: 9, minute: 30)
    
    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: []
    )
}

#Preview("ทำกิจกรรมครบแล้ว") {
    let date = TodayDashboardPreviewData.date(hour: 20)
    let completedActivities =
    ActivitySampleData
        .makeActivities(for: date)
        .map { activity in
            var completedActivity = activity
            completedActivity.isCompleted = true
            return completedActivity
        }
    
    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: completedActivities
    )
}

#Preview("Timeline - During meeting") {

    let date = TodayDashboardPreviewData.date(
        hour: 10,
        minute: 30
    )

    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: ActivitySampleData
            .makeActivities(for: date)
    )
}

#Preview("Timeline - Free time") {

    let date = TodayDashboardPreviewData.date(
        hour: 11,
        minute: 15
    )

    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: ActivitySampleData
            .makeActivities(for: date)
    )
}
