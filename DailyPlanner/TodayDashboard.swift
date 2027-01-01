import SwiftUI

struct TodayDashboard: View {
    
    @Environment(PlannerStore.self)
    private var store
    
    
    
    private var planningWindow: PlanningWindow {
        PlanningWindow(for: now)
    }
    
    
    let now: Date
    
    let onAdd: () -> Void
    
    let onActivityTap: (Activity) -> Void
    
    init(
        now: Date = Date(),
        onAdd: @escaping () -> Void = {},
        onActivityTap: @escaping (Activity) -> Void = { _ in }
    ) {

        self.now = now
        self.onAdd = onAdd
        self.onActivityTap = onActivityTap
    }
    
   
    
    private var currentActivity: Activity? {
        store.currentActivity(at: now)
    }
    
    private var nextActivity: Activity? {
        store.nextActivity(at: now)
    }
    
    //
    
    // MARK: - Planning Window
    
    private var dayStart: Date {
        planningWindow.start
    }
    
    private var dayEnd: Date {
        planningWindow.end
    }
    
    private var timelineItems: [TimelineItem] {
        TimelineBuilder.build(
            activities: store.activities,
            from: dayStart,
            to: dayEnd
        )
    }
    
    var body: some View {
        
        let items = timelineItems
        
        let currentFreeTime =
        TimelineBuilder.currentFreeTime(
            in: items,
            at: now
        )
        
        ZStack {
            AppColors.canvas.ignoresSafeArea()
            ScrollView {
                VStack(
                    alignment: .leading,
                    spacing: AppSpacing.sectionSpacing
                ) {
                    
                    TodayHeader(
                        date: now,
                        onAdd: onAdd
                    )
                    
                    //                    current activity
                    if let currentActivity {
                        CurrentActivityCard(
                            activity: currentActivity,
                            now: now
                        )
                    } else if let currentFreeTime {
                        FreeTimeCard (
                            interval: currentFreeTime,
                            now: now
                        )
                    }
                    
                    //        card
                    UpNextCard(
                        activity: nextActivity,
                        now: now
                    )
                    
                    //                    timeline
                    DailyTimelineView(
                        items: items,
                        now: now,
                        onActivityTap:  onActivityTap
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
#Preview("Empty schedule") {
    
    let date = TodayDashboardPreviewData.date(
        hour: 9,
        minute: 30
    )
    
    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: []
    )
}
#Preview("End of day") {
    
    let date = TodayDashboardPreviewData.date(
        hour: 23
    )
    
    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: ActivitySampleData
            .makeActivities(for: date)
    )
}
#Preview("Dark mode") {
    
    let date = TodayDashboardPreviewData.date(
        hour: 10,
        minute: 30
    )
    
    TodayDashboardPreviewData.dashboard(
        at: date,
        activities: ActivitySampleData
            .makeActivities(for: date)
    )
    .preferredColorScheme(.dark)
}

#Preview("Create activity flow") {

    ContentView()
        .environment(
            PlannerStore(
                activities: ActivitySampleData
                    .makeActivities(for: Date())
            )
        )
}
