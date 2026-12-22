import SwiftUI

struct CurrentActivityCard: View {

    let activity: Activity
    let now: Date

    // MARK: - Derived Values

    private var remainingMinutes: Int {
        max(
            0,
            Int(
                ceil(
                    activity.endTime
                        .timeIntervalSince(now) / 60
                )
            )
        )
    }

    private var progress: Double {
        let total = activity.endTime
            .timeIntervalSince(activity.startTime)

        guard total > 0 else {
            return 0
        }

        let elapsed = now
            .timeIntervalSince(activity.startTime)

        return min(max(elapsed / total, 0), 1)
    }

    // MARK: - View

    var body: some View {

        DSCard(background: AppColors.accentSurface) {

            VStack(
                alignment: .leading,
                spacing: AppSpacing.sm
            ) {

                Label(
                    "Happening now",
                    systemImage: "clock"
                )
                .font(AppTypography.label)
                .foregroundStyle(AppColors.accentContent)

                Text(activity.title)
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.textPrimary)

                HStack(spacing: AppSpacing.xs) {

                    Text(
                        activity.startTime,
                        format: .dateTime.hour().minute()
                    )

                    Text("–")

                    Text(
                        activity.endTime,
                        format: .dateTime.hour().minute()
                    )
                }
                .font(AppTypography.secondary)
                .foregroundStyle(AppColors.textSecondary)

                ProgressView(value: progress)
                    .tint(AppColors.accent)

                Text("\(remainingMinutes) minutes remaining")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
    }
}

#Preview{
    let now = Date()
    CurrentActivityCard(
        activity: Activity(
            title: "Team meeting",
            startTime: now.addingTimeInterval(1800),
            endTime: now.addingTimeInterval(5400),
            category: .work
        ), now: Date()
    ).padding()
}

#Preview("In progress") {

    let now = Date()

    CurrentActivityCard(
        activity: Activity(
            title: "Team meeting",
            startTime: now.addingTimeInterval(-1800),
            endTime: now.addingTimeInterval(1800),
            category: .work
        ),
        now: now
    )
    .padding()
}
