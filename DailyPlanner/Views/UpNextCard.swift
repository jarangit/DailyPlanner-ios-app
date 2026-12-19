import SwiftUI

struct UpNextCard: View {
    
    let activity: Activity?
    let now: Date
    
    private var isInProgress: Bool {
        activity?.isInProgress(at:  now) ?? false
    }
    
    private var accentColor: Color {
        activity == nil ? AppColors.freeTimeSurface : AppColors.accentSurface
    }
    
    private var contentColor: Color {
        activity == nil ? AppColors.freeTime: AppColors.accentContent
    }
    
    private var statusText: String {
        guard let activity else {
            return "All Clear"
        }
        
        if isInProgress {
            return "Happening now"
        }
        
        let minutes = max(
            1,
            Int(ceil(
                activity.startTime.timeIntervalSince(now) / 60
            ))
        )
        
        return "Up Next . In \(minutes) min"
    }
    
    private var progress: Double {
        guard let activity else {
            return 0
        }
        
        let total = activity.endTime.timeIntervalSince(activity.startTime)
        
        guard total > 0 else {
            return 0
        }
        
        let elapsed = now.timeIntervalSince(activity.startTime)
        
        return min(max(elapsed / total ,0),1 )
    }
    
    //    view
    var body:some View {
        DSCard(background: accentColor){
            VStack(alignment: .leading, spacing: AppSpacing.sm){
                HStack {
                    Text(statusText)
                        .font(AppTypography.label)
                        .foregroundStyle(contentColor)
                    
                    Spacer()
                    
                    Image(systemName: activity == nil ? "sun.max":"clock")
                        .font(AppTypography.sectionTitle)
                }
                .foregroundStyle(accentColor)
                
                if let activity {
                    Text(activity.title)
                        .font(AppTypography.cardTitle)
                        .foregroundStyle(contentColor)
                    
                    HStack(spacing: AppSpacing.xs){
                        Text(activity.startTime, format: .dateTime.hour().minute())
                    }
                    .font(AppTypography.secondary)
                    .foregroundStyle(AppColors.textSecondary)
                    
                    if isInProgress {
                        ProgressView(value: progress)
                            .tint(accentColor)
                        
                        Text(
                            "\(max(0, Int(ceil(activity.endTime.timeIntervalSince(now) / 60)))) minutes remaining"
                        )
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textSecondary)
                    }
                } else {
                    Text("Enjoy your free time.")
                        .font(AppTypography.cardTitle)
                        .fontWeight(.semibold)
                    
                    Text("No more activities scheduled.")
                        .font(AppTypography.sectionTitle)
                        .foregroundStyle(AppColors.textSecondary)
                    
                }
            }
            
        }
    }
}

#Preview("Upcoming") {
    let now = Date()
    
    UpNextCard(
        activity: Activity(
            title: "Team meeting",
            startTime: now.addingTimeInterval(1800),
            endTime: now.addingTimeInterval(5400),
            category: .work
        ),
        now: now
    )
    .padding()
}

#Preview("Empty") {
    UpNextCard(activity: nil, now: Date())
        .padding()
}
