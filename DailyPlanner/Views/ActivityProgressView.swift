import SwiftUI

struct ActivityProgressView: View {
    let completed: Int
    let total: Int
    
    private var progress: Double {
        guard total > 0 else { return 0 }
        
        return Double(completed) / Double(total)
    }
    
    var body: some View {
        DSCard(background: AppColors.canvas){
            VStack(alignment: .leading, spacing: AppSpacing.md ){
                HStack{
                    Text("Daily progress")
                        .font(AppTypography.sectionTitle)
                    
                    Spacer()
                    
                    Text(
                        progress,
                        format: .percent.precision(.fractionLength(0))
                    )
                    .font(AppTypography.body)
                    .monospacedDigit()
                }
                
                ProgressView(value: progress)
                    .tint(AppColors.accent)
                
                Text(
                    "\(completed) of \(total) completed"
                )
                .font(AppTypography.secondary)
                .foregroundStyle(AppColors.textSecondary)
            }
        }
    }
}

#Preview {
    ActivityProgressView(completed: 2, total: 4).padding()
}
