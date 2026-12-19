
import SwiftUI

struct TodayHeader: View {
    let date: Date
    let onAdd: () -> Void
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: date)
        
        switch hour {
        case 0..<12:
            return "Good morning."
        case 12..<18:
            return " Good afternoon."
        default:
            return "Good evening."
        }
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: AppSpacing.lg){
            VStack(alignment: .leading, spacing: AppSpacing.compactContentSpacing) {
                
                Text(
                    date,
                    format: .dateTime
                        .weekday(.wide)
                        .month(.wide)
                        .day()
                )
                .font(AppTypography.secondary)
                .foregroundStyle(AppColors.textSecondary)
                
                Text(greeting)
                    .font(AppTypography.screenTitle)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )
            }
            
            Spacer(minLength: 0)
            
            Button(action: onAdd) {
                ZStack {
                    Circle()
                        .fill(AppColors.accentSurface)
                    
                    Image(systemName: "plus")
                        .font(AppTypography.sectionTitle)
                        .fontWeight(.medium)
                        .foregroundStyle(AppColors.accentContent)
                }
                .frame(width: AppSpacing.xxxl, height: AppSpacing.xxxl)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add activity")
        }
    }
    
}

#Preview {
    TodayHeader(date: Date(), onAdd: {})
        .padding(AppSpacing.xl)
}
