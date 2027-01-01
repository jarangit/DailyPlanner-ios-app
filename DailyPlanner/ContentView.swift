import SwiftUI
import Foundation
import Combine

struct ContentView: View {

    @Environment(PlannerStore.self)
    private var store

    @Environment(\.scenePhase)
    private var scenePhase

    @State private var presentation:
        ActivityPresentation?

    var body: some View {

        TimelineView(.everyMinute) { context in

            if let day = CalendarDay(
                containing: context.date
            ) {

                dashboardContent(
                    now: context.date,
                    day: day
                )
                .task(id: day.start) {

                    store.ensureActivitiesLoaded(
                        for: context.date
                    )
                }

            } else {

                ContentUnavailableView(
                    "Unable to determine today's date",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text(
                        "Please check your date and time settings."
                    )
                )
            }
        }
        .onChange(of: scenePhase) { _, phase in

            if phase == .active {

                refreshActivities()
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: .NSSystemTimeZoneDidChange
            )
        ) { _ in

            refreshActivities()
        }
        .sheet(item: $presentation) { request in

            ActivityFormView(
                mode: request.mode
            )
        }
    }

    @ViewBuilder
    private func dashboardContent(
        now: Date,
        day: CalendarDay
    ) -> some View {

        if let error = store.loadingError {

            ContentUnavailableView {

                Label(
                    "Unable to load activities",
                    systemImage:
                        "calendar.badge.exclamationmark"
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

                now: now,

                onAdd: {

                    presentation = ActivityPresentation(
                        mode: .create(date: now)
                    )
                },

                onActivityTap: { activity in

                    presentation = ActivityPresentation(
                        mode: .edit(activity: activity)
                    )
                }
            )
        }
    }

    private func refreshActivities() {

        store.ensureActivitiesLoaded(
            for: Date()
        )
    }
}
