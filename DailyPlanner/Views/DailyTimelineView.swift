
import SwiftUI

struct DailyTimelineView: View {

    let items: [TimelineItem]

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

                        switch item {

                        case .activity(let activity):
                            TimelineRow(
                                activity: activity
                            )

                        case .freeTime(let start, let end):
                            FreeTimeRow(
                                start: start,
                                end: end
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
        ]
    )
    .padding()
}

#Preview("Empty") {
    DailyTimelineView(items: [])
        .padding()
}
