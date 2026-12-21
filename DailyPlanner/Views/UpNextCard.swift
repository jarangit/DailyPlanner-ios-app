import SwiftUI

struct UpNextCard: View {

    let activity: Activity?
    let now: Date

    private var minutesUntilStart: Int {
        guard let activity else {
            return 0
        }

        return max(
            0,
            Int(
                ceil(
                    activity.startTime
                        .timeIntervalSince(now) / 60
                )
            )
        )
    }

    var body: some View {

        DSCard(background: AppColors.cardSurface) {

            VStack(
                alignment: .leading,
                spacing: AppSpacing.sm
            ) {

                Label(
                    "Up next",
                    systemImage: "arrow.right"
                )
                .font(AppTypography.label)
                .foregroundStyle(AppColors.textSecondary)

                if let activity {

                    Text(activity.title)
                        .font(AppTypography.cardTitle)
                        .foregroundStyle(AppColors.textPrimary)

                    Text(
                        activity.startTime,
                        format: .dateTime.hour().minute()
                    )
                    .font(AppTypography.secondary)
                    .foregroundStyle(AppColors.textSecondary)

                    Text("Starts in \(minutesUntilStart) min")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textSecondary)

                } else {

                    Text("All clear")
                        .font(AppTypography.cardTitle)

                    Text("No more activities scheduled today.")
                        .font(AppTypography.secondary)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
    }
}

#Preview("Upcoming") {
    let now = Date()
    
    UpNextCard(
        activity: Activity(
            title: "Team meeting",
            startTime: now.addingTimeInterval(1800),
            endTime: now.addingTimeInterval(5400),
            category: .work
        ),
        now: now
    )
    .padding()
}

#Preview("Empty") {
    UpNextCard(activity: nil, now: Date())
        .padding()
}
