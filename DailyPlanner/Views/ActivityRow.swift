
import SwiftUI

struct ActivityRow: View {

    let activity: Activity

    var body: some View {
        HStack(spacing: AppSpacing.md) {

            Image(systemName: activity.category.iconName)
                .font(AppTypography.sectionTitle)
                .foregroundStyle(AppColors.accent)
                .frame(width: 44, height: 44)
                .background(AppColors.accentSurface)
                .clipShape(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                )

            VStack(alignment: .leading, spacing: AppSpacing.xs) {

                Text(activity.title)
                    .font(AppTypography.sectionTitle)
                    .foregroundStyle(AppColors.textPrimary)

                Text(activity.category.displayName)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textSecondary)
//
//                if let note = activity.note {
//                    Text(note)
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: AppSpacing.xs) {

                Text(
                    activity.startTime,
                    format: .dateTime.hour().minute()
                )
                .font(AppTypography.secondary)
                .foregroundStyle(AppColors.textPrimary)

                Text("\(activity.durationMinutes) min")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .padding(.vertical, AppSpacing.sm)
    }
}

#Preview {
    ActivityRow(
        activity: Activity(
            title: "Team meeting",
            startTime: Date(),
            endTime: Date().addingTimeInterval(3600),
            category: .work,
            note: "Discuss project progress"
        )
    )
    .padding()
}
