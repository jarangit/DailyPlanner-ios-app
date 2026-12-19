
import SwiftUI

struct DailyTimelineView: View {

    let items: [TimelineItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            Text("Your timeline")
                .font(.title2)
                .fontWeight(.semibold)

            if items.isEmpty {

                Text("Nothing scheduled today.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

            } else {

                LazyVStack(
                    alignment: .leading,
                    spacing: 12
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
