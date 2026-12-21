
import SwiftUI

struct ActivityRow: View {
    
    let activity: Activity
    let onToggleCompletion: () -> Void
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            
            Button(action: onToggleCompletion) {
                Image(
                    systemName: activity.isCompleted
                    ? "checkmark.circle.fill"
                    : "circle"
                )
                .font(.title2)
                .foregroundStyle(
                    activity.isCompleted
                    ? AppColors.freeTime
                    : AppColors.textSecondary
                )
                .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                activity.isCompleted
                ? "Mark \(activity.title) as incomplete"
                : "Mark \(activity.title) as complete"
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
    ActivityRow(activity: Activity(
        title: "Team meeting",
        startTime: Date(),
        endTime: Date().addingTimeInterval(3600),
        category: .work,
        note: "Discuss project progress"
    ),
                onToggleCompletion: {
        print("test toggle")
    }
    )
    
    .padding()
    
}
