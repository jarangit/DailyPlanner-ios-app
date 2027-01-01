import SwiftUI

struct ContentView: View {

    @Environment(PlannerStore.self)
    private var store

    @Environment(\.scenePhase)
    private var scenePhase

    var body: some View {

        TimelineView(.everyMinute){ context in

            let day = CalendarDay(
                containing: context.date
            )

            Group {

                if let error = store.loadingError {

                    ContentUnavailableView {

                        Label(
                            "Unable to load activities",
                            systemImage: "calendar.badge.exclamationmark"
                        )

                    } description: {

                        Text(error)

                    } actions: {

                        Button("Try again") {

                            store.loadActivities(
                                for: Date()
                            )
                        }
                    }

                } else if let loadedDay = store.loadedDay,
                          loadedDay != day {

                    ProgressView(
                        "Loading activities..."
                    )

                } else {

                    TodayDashboard(
                        now: context.date
                    )
                }
            }
            .task(id: day?.start) {

                store.ensureActivitiesLoaded(
                    for: context.date
                )
            }
        }
        .onChange(of: scenePhase) { _, phase in

            if phase == .active {

                store.ensureActivitiesLoaded(
                    for: Date()
                )
            }
        }
    }
}
