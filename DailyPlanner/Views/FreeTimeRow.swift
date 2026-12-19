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
        HStack(alignment: .top, spacing: AppSpacing.lg) {
            
            VStack(alignment: .leading, spacing: 4) {
                Text(
                    start,
                    format: .dateTime.hour().minute()
                )
                .font(AppTypography.sectionTitle)
                .foregroundStyle(AppColors.textSecondary)
                
                Text(
                    end,
                    format: .dateTime.hour().minute()
                )
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textSecondary)
            }
            .frame(
                alignment: .leading)
            
            HStack(spacing: 12) {
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Free time")
                        .font(AppTypography.sectionTitle)
                        .fontWeight(.medium)
                    
                    Text(durationText)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
                
                Spacer(minLength: 0)
                
           
            }
            .padding(AppSpacing.lg)
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
            .padding(.leading, 12)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.teal.opacity(0.5))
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
