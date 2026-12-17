import SwiftUI

struct UpNextCard: View {
    
    let activity: Activity?
    let now: Date
    
    private var isInProgress: Bool {
        activity?.isInProgress(at:  now) ?? false
    }
    
    private var accentColor: Color {
        activity == nil ? .teal : .orange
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
        VStack(alignment: .leading, spacing: 12){
            HStack {
                Text(statusText)
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Image(systemName: activity == nil ? "sun.max":"clock")
                    .font(.title3)
            }
            .foregroundStyle(accentColor)
            
            if let activity {
                Text(activity.title)
                    .font(.title)
                    .fontWeight(.semibold)
                
                HStack(spacing: 4){
                    Text(activity.startTime, format: .dateTime.hour().minute())
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                
                if isInProgress {
                    ProgressView(value: progress)
                        .tint(accentColor)
                    
                    Text(
                        "\(max(0, Int(ceil(activity.endTime.timeIntervalSince(now) / 60)))) minutes remaining"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            } else {
                Text("Enjoy your free time.")
                    .font(.title)
                    .fontWeight(.semibold)
                
                Text("No more activities scheduled.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(accentColor.opacity(0.12))
        .clipShape(
            RoundedRectangle(cornerRadius: 24)
        )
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
