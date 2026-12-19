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
        HStack(alignment: .top, spacing: 12) {
            
            VStack(alignment: .leading, spacing: 4) {
                Text(
                    start,
                    format: .dateTime.hour().minute()
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                
                Text(
                    end,
                    format: .dateTime.hour().minute()
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .frame(
                alignment: .leading)
            
            HStack(spacing: 12) {
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Free time")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(durationText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer(minLength: 0)
                
           
            }
            .padding(16)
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
