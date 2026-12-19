import SwiftUI

struct FreeTimeRow: View {
    let start: Date
    let end: Date
    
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
                width: AppSpacing.timelineTimeColumnWidth,
                alignment: .leading
            )
            
            VStack(alignment: .leading, spacing: AppSpacing.xs ){

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Free time")
                        .font(AppTypography.sectionTitle)
                        .foregroundStyle(AppColors.textPrimary)
                    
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
            .clipShape(
                RoundedRectangle(cornerRadius: AppRadius.card)
            )
            .padding(.leading, AppSpacing.md)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: AppRadius.timelineIndicator)
                    .fill(AppColors.freeTimeSurface)
                    .frame(width: 3)
            }
        }
    }
}
#Preview {
    FreeTimeRow(
        start: Date(),
        end: Date().addingTimeInterval(5400)
    )
    .padding()
}
