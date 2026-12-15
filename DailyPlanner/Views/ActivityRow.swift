
import SwiftUI

struct ActivityRow: View {

    let activity: Activity

    var body: some View {
        HStack(spacing: 12) {

            Image(systemName: activity.category.iconName)
                .font(.system(size: 18))
                .foregroundStyle(.orange)
                .frame(width: 44, height: 44)
                .background(Color.orange.opacity(0.12))
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )

            VStack(alignment: .leading, spacing: 4) {

                Text(activity.title)
                    .font(.headline)

                Text(activity.category.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
//
//                if let note = activity.note {
//                    Text(note)
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {

                Text(
                    activity.startTime,
                    format: .dateTime.hour().minute()
                )
                .font(.subheadline)

                Text("\(activity.durationMinutes) min")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ActivityRow(
        activity: Activity(
            title: "Team meeting",
            startTime: Date(),
            endTime: Date().addingTimeInterval(3600),
            category: .work,
            note: "Discuss project progress"
        )
    )
    .padding()
}
