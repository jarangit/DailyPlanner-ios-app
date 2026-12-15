//
//  ContentView.swift
//  DailyPlanner
//
//  Created by Jaran Donchaaim on 15/12/2569 BE.
//

import SwiftUI

struct ContentView: View {
    
    let activities: [Activity]
    let now: Date
    
    init(
        activities: [Activity]? = nil,
        now: Date = Date()
    ){
        self.now = now
        self.activities = activities ?? ActivitySampleData.makeActivities(for: now)
    }
    
    var sortedActivities: [Activity] {
        activities.sorted {
            $0.startTime < $1.startTime
        }
    }
    
    var nextActivity: Activity? {
        sortedActivities.first {
            $0.isUpcoming(at: now)
        }
    }
    
    var totalMinutes: Int {
        activities
            .filter { $0.isValid }
            .reduce(0) {
                $0 + $1.durationMinutes
            }
    }
    
    var greeting: String {
        let hour = Calendar.current.component(
            .hour,
            from: now
        )
        
        switch hour {
        case 0..<12:
            return "Good morning."
        case 12..<18:
            return "Good afternoon."
        default:
            return "Good evening."
        }
    }
    
    var body: some View {
        ScrollView{
            VStack (alignment: .leading, spacing: 24){
                
                //            getting
                VStack (alignment: .leading, spacing: 8){
                    Text(
                        now,
                        format: .dateTime
                            .weekday(.wide)
                            .month(.wide)
                            .day()
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    
                    Image(systemName: "sun.max.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.orange)
                    
                    Text(greeting)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Here's what your day looks like.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                //        card
                VStack(alignment: .leading, spacing: 8) {
                    Text("UP NEXT")
                        .font(.caption)
                        .fontWeight(.semibold)
                    
                    if let activity = nextActivity {
                        Text(activity.title)
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text(
                            activity.startTime,
                            format: .dateTime.hour().minute()
                        )
                        
                        Text(
                            "\(activity.durationMinutes) minutes"
                        )
                        .font(.subheadline)
                    } else {
                        Text("No upcoming activities")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("You're free for now.")
                            .font(.subheadline)
                    }
                    
                    
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(Color.orange.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                
                //            activity sumary
                
                VStack(spacing: 4){
                    HStack{
                        Text("Your Activities")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Text("\(activities.count) activities")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                    }
                    //                activities list
                    VStack(spacing: 4) {
                        ForEach(sortedActivities, id: \.id) { activity in
                            ActivityRow(activity: activity)
                        }
                    }
                }
                
                
                
                //card free time
                VStack(alignment: .leading, spacing: 8){
                    Text("FREE TIME")
                        .font(.caption)
                        .fontWeight(.semibold)
                    
                    Text("2 hours available")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("07:00 - 09:00")
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(Color.green.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                
                Spacer()
                
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            
        }
    }
}

#Preview("Morning") {
    let date = Calendar.current.date(
        bySettingHour: 9,
        minute: 30,
        second: 0,
        of: Date()
    ) ?? Date()
    
    ContentView(now: date)
}

#Preview("Evening") {
    let date = Calendar.current.date(
        bySettingHour: 20,
        minute: 0,
        second: 0,
        of: Date()
    ) ?? Date()
    
    ContentView(now: date)
}
