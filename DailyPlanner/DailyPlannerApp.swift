//
//  DailyPlannerApp.swift
//  DailyPlanner
//
//  Created by Jaran Donchaaim on 15/12/2569 BE.
//

import SwiftUI

@main
struct DailyPlannerApp: App {
    @State private var store = PlannerStore(
        activities: ActivitySampleData.makeActivities(
            for: Date()
        )
    )
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
