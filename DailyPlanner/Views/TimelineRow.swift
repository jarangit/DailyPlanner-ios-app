import SwiftUI

struct TimelineRow:View {
    let activity: Activity
    
    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.md){
            
            //            timeline column
            VStack(alignment: .leading, spacing: AppSpacing.xs ){
                Text(
                    activity.startTime,
                    format: .dateTime.hour().minute()
                )
                .font(AppTypography.secondary)
                .fontWeight(.medium)
                .foregroundStyle(AppColors.textPrimary)
                
                Text(
                    activity.endTime,
                    format: .dateTime.hour().minute()
                )
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textSecondary)
            }
            .frame(
                width: AppSpacing.timelineTimeColumnWidth,
                alignment: .leading
            )
            
            //            activity content
            VStack(alignment: .leading, spacing: AppSpacing.xs ){
                Label(
                    activity.category.displayName,
                    systemImage: activity.category.iconName
                )
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.accentContent)
                
                Text(activity.title)
                    .font(AppTypography.sectionTitle)
                    .foregroundStyle(AppColors.textPrimary)
                    .strikethrough(activity.isCompleted)
                
                if let note = activity.note {
                    Text(note)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
                Text("\(activity.durationMinutes) minutes")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textSecondary)
                Spacer(minLength: 0)

            }

            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(AppSpacing.cardPadding)
            .background(AppColors.accentSurface)
            .clipShape(
                RoundedRectangle(cornerRadius: AppRadius.card)
            )
            .padding(.leading, AppSpacing.md)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: AppRadius.timelineIndicator)
                    .fill(AppColors.accent)
                    .frame(width: 3)
            }
        }
    }
}

#Preview {
    TimelineRow(
        activity: ActivitySampleData.makeActivities()[0]
    )
    .padding()
}
