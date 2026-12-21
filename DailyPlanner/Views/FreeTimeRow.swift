import SwiftUI

struct FreeTimeRow: View {
    let start: Date
    let end: Date
    let status: TimelineStatus
    
    private var durationMinutes: Int {
        max(
            0,
            Int(end.timeIntervalSince(start) / 60)
        )
    }
    
    private var durationText: String {
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60
        
        if hours == 0 {
            return "\(minutes) min available"
        }
        
        if minutes == 0 {
            return "\(hours) hr available"
        }
        
        return "\(hours) hr \(minutes) min available"
    }
    
    //    func
    private var backgroundColor: Color {
        
        switch status {
            
        case .past, .upcoming:
            return AppColors.cardSurface
            
        case .current:
            return AppColors.freeTimeSurface
        }
    }
    
    private var indicatorColor: Color {
        
        switch status {
            
        case .past:
            return AppColors.textSecondary
            
        case .current, .upcoming:
            return AppColors.freeTime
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
        
        HStack(alignment: .top, spacing: AppSpacing.md) {
            
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(
                    start,
                    format: .dateTime.hour().minute()
                )
                .font(AppTypography.secondary)
                .fontWeight(.medium)
                .foregroundStyle(AppColors.textPrimary)
                
                Text(
                    end,
                    format: .dateTime.hour().minute()
                )
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textSecondary)
            }
            .frame(
                width: AppLayout.timelineTimeColumnWidth,
                alignment: .leading
            )
            
            VStack(alignment: .leading, spacing: AppSpacing.xs ){
                
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    
                    if status == .current {

                        Label(
                            "Now",
                            systemImage: "clock"
                        )
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.freeTime)
                    }
                    Text("Free time")
                        .font(AppTypography.sectionTitle)
                        .foregroundStyle(titleColor)
                    
                    Text(durationText)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
                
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
                    .fill(indicatorColor)                    .frame(width: 3)
            }
        }
    }
}

#Preview("Free time states") {

    let start = Date()
    let end = start.addingTimeInterval(3600)

    VStack(spacing: AppSpacing.md) {

        FreeTimeRow(
            start: start,
            end: end,
            status: .past
        )

        FreeTimeRow(
            start: start,
            end: end,
            status: .current
        )

        FreeTimeRow(
            start: start,
            end: end,
            status: .upcoming
        )
    }
    .padding()
}
