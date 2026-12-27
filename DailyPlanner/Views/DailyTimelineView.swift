
import SwiftUI

struct DailyTimelineView: View {
    
    let items: [TimelineItem]
    let now: Date
    let onActivityTap: (Activity) -> Void
    
    init(
        items: [TimelineItem],
        now: Date,
        onActivityTap: @escaping (Activity) -> Void = { _ in }
    ) {

        self.items = items
        self.now = now
        self.onActivityTap = onActivityTap
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.timelineContentSpacing) {
            
            Text("Your timeline")
                .font(AppTypography.sectionTitle)
            
            if items.isEmpty {
                
                Text("Nothing scheduled today.")
                    .font(AppTypography.secondary)
                    .foregroundStyle(AppColors.textSecondary)
                
            } else {
                
                LazyVStack(
                    alignment: .leading,
                    spacing: AppSpacing.md
                ) {
                    ForEach(items) { item in
                        
                        let status = item.status(at: now)
                        
                        switch item {
                            
                        case .activity(let activity):
                            Button {
                                onActivityTap(activity)
                            } label: {
                                TimelineRow(
                                    activity: activity,
                                    status: status
                                )
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("Edit activity")
                            
                        case .freeTime(let start, let end):
                            FreeTimeRow(
                                start: start,
                                end: end,
                                status: status
                            )
                        }
                    }
                }
            }
        }
    }
}
#Preview("With activities") {
    let start = Date()
    let end = start.addingTimeInterval(3600)
    
    let activity = Activity(
        title: "Team meeting",
        startTime: start,
        endTime: end,
        category: .work
    )
    
    DailyTimelineView(
        items: [
            .activity(activity),
            .freeTime(
                start: end,
                end: end.addingTimeInterval(3600)
            )
        ],
        now: Date()
    )
    .padding()
}

#Preview("Empty") {
    DailyTimelineView(
        items: [],
        now: Date()
    )
    .padding()
}


