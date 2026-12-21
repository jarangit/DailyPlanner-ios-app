import SwiftUI


struct ContentView: View {
    var body: some View {
        TimelineView(
            .periodic(from: .now, by: 60)
        ){ context in
            TodayDashboard(
                now: context.date
            )
            
        }
    }
}

