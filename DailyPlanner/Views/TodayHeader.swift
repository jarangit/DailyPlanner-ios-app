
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
        HStack(alignment: .center, spacing: 16){
            VStack(alignment: .leading, spacing: 6) {
                
                Text(
                    date,
                    format: .dateTime
                        .weekday(.wide)
                        .month(.wide)
                        .day()
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                
                Text(greeting)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )
            }
            
            Spacer(minLength: 0)
            
            Button(action: onAdd) {
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.15))
                    
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundStyle(.orange)
                }
                .frame(width: 48, height: 48)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add activity")
        }
    }
    
}

#Preview {
    TodayHeader(date: Date(), onAdd: {})
        .padding(24)
}
