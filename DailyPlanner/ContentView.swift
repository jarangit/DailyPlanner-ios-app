import SwiftUI


struct ContentView: View {
    var body: some View {
        TimelineView(
            .everyMinute
        ){ context in
            TodayDashboard(
                now: context.date
            )
            
        }
    }
}

