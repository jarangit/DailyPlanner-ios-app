import SwiftUI

struct TimelineRow:View {
    
    let activity: Activity
    let status: TimelineStatus
    
    init(activity: Activity, status: TimelineStatus) {
        self.activity = activity
        self.status = status
    }
    //    presentation
    private var backgroundColor: Color {
        
        switch status {
            
        case .past:
            return AppColors.cardSurface
            
        case .current:
            return AppColors.accentSurface
            
        case .upcoming:
            return AppColors.cardSurface
        }
    }
    
    private var indicatorColor: Color {
        
        switch status {
            
        case .past:
            return AppColors.textSecondary
            
        case .current:
            return AppColors.accent
            
        case .upcoming:
            return AppColors.accentSurface
        }
    }
    
    
    private var titleColor: Color {
        
        switch status {
            
        case .past:
            return AppColors.textSecondary
            
        case .current, .upcoming:
            return AppColors.textPrimary
        }
    }
    
    //    view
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
                width: AppLayout.timelineTimeColumnWidth,
                alignment: .leading
            )
            
            //            activity content
            VStack(alignment: .leading, spacing: AppSpacing.xs ){
                if status == .current {
                    Label(
                        "Now",
                        systemImage: "clock"
                    )
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.accentContent)
                }
                Label(
                    activity.category.displayName,
                    systemImage: activity.category.iconName
                )
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.accentContent)
                
                Text(activity.title)
                    .font(AppTypography.sectionTitle)
                    .foregroundStyle(titleColor)
                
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
            .background(backgroundColor)
            .clipShape(
                RoundedRectangle(cornerRadius: AppRadius.card)
            )
            .padding(.leading, AppSpacing.md)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: AppRadius.timelineIndicator)
                    .fill(indicatorColor)
                    .frame(width: 3)
            }
        }
    }
}

#Preview("Timeline states") {

    let activity = ActivitySampleData
        .makeActivities()[0]

    VStack(spacing: AppSpacing.md) {

        TimelineRow(
            activity: activity,
            status: .past
        )

        TimelineRow(
            activity: activity,
            status: .current
        )

        TimelineRow(
            activity: activity,
            status: .upcoming
        )
    }
    .padding()
}

#Preview("Accessibility") {

    TimelineRow(
        activity: ActivitySampleData
            .makeActivities()[0],
        status: .current
    )
    .padding()
    .environment(
        \.dynamicTypeSize,
        .accessibility3
    )
}
