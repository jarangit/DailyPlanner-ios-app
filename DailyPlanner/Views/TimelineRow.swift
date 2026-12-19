import SwiftUI

struct TimelineRow:View {
    let activity: Activity
    
    var body: some View {
        HStack(alignment: .top, spacing: 12){
            
            //            timeline column
            VStack(alignment: .leading, spacing: 4 ){
                Text(
                    activity.startTime,
                    format: .dateTime.hour().minute()
                )
                .font(.subheadline)
                .fontWeight(.medium)
                
                Text(
                    activity.endTime,
                    format: .dateTime.hour().minute()
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            
            //            activity content
            VStack(alignment: .leading, spacing: 8 ){
                Label(
                    activity.category.displayName,
                    systemImage: activity.category.iconName
                )
                .font(.caption)
                .foregroundStyle(.orange)
                
                Text(activity.title)
                    .font(.headline)
                    .strikethrough(activity.isCompleted)
                
                if let note = activity.note {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text("\(activity.durationMinutes) minutes")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(16)
            .background(Color.orange.opacity(0.07))
            .clipShape(
                RoundedRectangle(cornerRadius: 16)
            )
            .padding(.leading, 12)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.orange.opacity(0.6))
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
